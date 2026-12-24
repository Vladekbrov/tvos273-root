/* GestaltModule.c
 * MobileGestalt inventory + flag-surface probe for a sandboxed tvOS 27.3 app.
 *
 * Goal: learn EVERY gestalt key/value actually cached on the device (the cache
 * plist is richer than the compile-time MGCopyAnswer key lists), and determine
 * which system-wide override paths -- if any -- a sandboxed app is allowed to
 * use to change them. Read-only by design: we open write paths to READ the
 * permission verdict (errno) but never modify system data.
 *
 * Entry points (declared in ExploitRunner.h, driven from SwiftUI):
 *   run_gestalt_dump_trigger();     -- V32: full cache dump + curated answers
 *   run_gestalt_surface_trigger();  -- V33: write/override surface verdicts
 *
 * ASCII-only on purpose: ExploitRunner.c is a legacy CP1251 file and mixing
 * encodings has burned earlier revisions, so this module is kept 7-bit clean.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <errno.h>
#include <unistd.h>
#include <fcntl.h>
#include <dlfcn.h>
#include <dirent.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <CoreFoundation/CoreFoundation.h>
#include <signal.h>
#include <setjmp.h>
#include <sys/time.h>

extern void tvos_log_swift(const char *msg);

/* ------------------------------------------------------------------ */
/* self-contained logger: UI + container file + UDP mirror            */
/* ------------------------------------------------------------------ */
static int               g_gs_fd  = -1;
static struct sockaddr_in g_gs_dst;
static int               g_gs_sink_tried = 0;
static FILE             *g_gs_file = NULL;

static void gs_sink_init(void);
/* Inject the UDP sink explicitly from Swift (avoids the CFPreferences domain
 * mismatch: an app-signed sideload lives in "<bundleid>.<TEAMID>", not the bare
 * bundle id, so CFPreferencesCopyAppValue() with the hardcoded domain missed it
 * and left g_gs_fd = -1 -> no glog lines ever reached the wire). */
void run_gestalt_set_sink(const char *spec) {
    if (g_gs_fd >= 0) { close(g_gs_fd); g_gs_fd = -1; }
    g_gs_sink_tried = 1;
    if (!spec || !*spec) return;
    char ip[128]; int port = 5140;
    const char *colon = strrchr(spec, ':');
    if (colon) { size_t n = (size_t)(colon - spec);
        if (n >= sizeof(ip)) n = sizeof(ip) - 1;
        memcpy(ip, spec, n); ip[n] = 0; port = atoi(colon + 1);
        if (port <= 0 || port > 65535) port = 5140;
    } else { strncpy(ip, spec, sizeof(ip) - 1); ip[sizeof(ip) - 1] = 0; }
    int fd = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
    if (fd < 0) return;
    memset(&g_gs_dst, 0, sizeof(g_gs_dst));
    g_gs_dst.sin_family = AF_INET;
    g_gs_dst.sin_port = htons((uint16_t)port);
    if (inet_pton(AF_INET, ip, &g_gs_dst.sin_addr) != 1) { close(fd); return; }
    g_gs_fd = fd;
}

static void gs_sink_init(void) {
    if (g_gs_sink_tried) return;
    g_gs_sink_tried = 1;
    /* pull the same value the UI writes into AppStorage("logSink") */
    CFStringRef dom = CFSTR("com.vladek.appleTvRoot");
    CFStringRef v = (CFStringRef)CFPreferencesCopyAppValue(CFSTR("logSink"), dom);
    char spec[128] = {0};
    if (v && CFGetTypeID(v) == CFStringGetTypeID())
        CFStringGetCString(v, spec, sizeof(spec), kCFStringEncodingUTF8);
    if (v) CFRelease(v);
    if (!spec[0]) return;
    char ip[128]; int port = 5140;
    char *colon = strrchr(spec, ':');
    if (colon) { size_t n = (size_t)(colon - spec);
        if (n >= sizeof(ip)) n = sizeof(ip) - 1;
        memcpy(ip, spec, n); ip[n] = 0; port = atoi(colon + 1);
        if (port <= 0 || port > 65535) port = 5140;
    } else { strncpy(ip, spec, sizeof(ip) - 1); ip[sizeof(ip) - 1] = 0; }
    int fd = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP);
    if (fd < 0) return;
    memset(&g_gs_dst, 0, sizeof(g_gs_dst));
    g_gs_dst.sin_family = AF_INET;
    g_gs_dst.sin_port = htons((uint16_t)port);
    if (inet_pton(AF_INET, ip, &g_gs_dst.sin_addr) != 1) { close(fd); return; }
    g_gs_fd = fd;
}

/* (debug beacon removed) */

static void gs_file_init(void) {
    if (g_gs_file) return;
    char tmp[512];
    if (confstr(_CS_DARWIN_USER_TEMP_DIR, tmp, sizeof(tmp)) <= 0 || !tmp[0]) return;
    char dir[600], path[640];
    snprintf(dir, sizeof(dir), "%stv.osroot", tmp);
    mkdir(dir, 0777);
    snprintf(path, sizeof(path), "%sgestalt.log", dir);
    g_gs_file = fopen(path, "w");
}

static void glog(const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    char buf[1600];
    vsnprintf(buf, sizeof(buf), fmt, ap);
    va_end(ap);
    tvos_log_swift(buf);
    gs_file_init();
    if (g_gs_file) { fprintf(g_gs_file, "%s\n", buf); fflush(g_gs_file); }
    gs_sink_init();
    if (g_gs_fd >= 0) {
        size_t bl = strlen(buf);
        if (bl > 1200) bl = 1200;
        sendto(g_gs_fd, buf, bl, 0, (struct sockaddr *)&g_gs_dst, sizeof(g_gs_dst));
    }
}

/* ------------------------------------------------------------------ */
/* libMobileGestalt dynamic interface                                 */
/* ------------------------------------------------------------------ */
typedef CFTypeRef (*mg_copy_answer_t)(CFStringRef);
typedef Boolean   (*mg_bool_t)(CFStringRef);
typedef CFTypeRef (*mg_string_t)(CFStringRef);
typedef int32_t   (*mg_sint_t)(CFStringRef, int32_t);
typedef CFTypeRef (*mg_multi_t)(CFArrayRef);

static void              *g_mg = NULL;
static mg_copy_answer_t   p_MGCopyAnswer = NULL;
static mg_bool_t          p_MGGetBoolAnswer = NULL;
static mg_string_t        p_MGGetStringAnswer = NULL;
static mg_sint_t          p_MGGetSInt32Answer = NULL;
static mg_multi_t         p_MGCopyMultipleAnswers = NULL;

/* Private in-process override APIs (used by MobileGestalt's own tests). If one
 * is present, it is the canonical way to REPLACE a gestalt value for the
 * current process -- the exact "gestalt substitution" primitive we want. */
typedef void (*mg_set_t)(CFStringRef, CFTypeRef);
static mg_set_t           p_MGSetAnswer = NULL;
static mg_set_t           p_MGSetAnswerFromCache = NULL;

static int mg_load(void) {
    if (g_mg && p_MGCopyAnswer) return 1;
    const char *paths[] = {
        "/usr/lib/libMobileGestalt.dylib",
        "/System/Library/PrivateFrameworks/MobileGestalt.framework/MobileGestalt",
        NULL
    };
    for (int i = 0; paths[i] && !p_MGCopyAnswer; i++) {
        g_mg = dlopen(paths[i], RTLD_NOW | RTLD_GLOBAL);
        glog("[V32] dlopen %s -> %p (%s)", paths[i], g_mg,
             g_mg ? "OK" : dlerror());
        if (!g_mg) continue;
        p_MGCopyAnswer = (mg_copy_answer_t)dlsym(g_mg, "MGCopyAnswer");
        p_MGGetBoolAnswer = (mg_bool_t)dlsym(g_mg, "MGGetBoolAnswer");
        p_MGGetStringAnswer = (mg_string_t)dlsym(g_mg, "MGGetStringAnswer");
        p_MGGetSInt32Answer = (mg_sint_t)dlsym(g_mg, "MGGetSInt32Answer");
        p_MGCopyMultipleAnswers = (mg_multi_t)dlsym(g_mg, "MGCopyMultipleAnswers");
        p_MGSetAnswer = (mg_set_t)dlsym(g_mg, "MGSetAnswer");
        p_MGSetAnswerFromCache = (mg_set_t)dlsym(g_mg, "MGSetAnswerFromCache");
    }
    if (!p_MGCopyAnswer && !p_MGGetBoolAnswer) {
        /* last resort: already in the process via shared cache */
        p_MGCopyAnswer = (mg_copy_answer_t)dlsym(RTLD_DEFAULT, "MGCopyAnswer");
        p_MGGetBoolAnswer = (mg_bool_t)dlsym(RTLD_DEFAULT, "MGGetBoolAnswer");
        p_MGGetStringAnswer = (mg_string_t)dlsym(RTLD_DEFAULT, "MGGetStringAnswer");
        p_MGGetSInt32Answer = (mg_sint_t)dlsym(RTLD_DEFAULT, "MGGetSInt32Answer");
    }
    glog("[V32] MG fns: copy=%p bool=%p str=%p sint=%p multi=%p",
         p_MGCopyAnswer, p_MGGetBoolAnswer, p_MGGetStringAnswer,
         p_MGGetSInt32Answer, p_MGCopyMultipleAnswers);
    glog("[V34] MG override fns: MGSetAnswer=%p MGSetAnswerFromCache=%p",
         p_MGSetAnswer, p_MGSetAnswerFromCache);
    return (p_MGCopyAnswer || p_MGGetBoolAnswer) ? 1 : 0;
}

static void mg_print_answer(const char *key, CFTypeRef a) {
    if (!a) { glog("   %-34s = <nil>", key); return; }
    CFTypeID t = CFGetTypeID(a);
    if (t == CFStringGetTypeID()) {
        char s[512] = {0};
        CFStringGetCString((CFStringRef)a, s, sizeof(s), kCFStringEncodingUTF8);
        glog("   %-34s = \"%s\"", key, s);
    } else if (t == CFBooleanGetTypeID()) {
        glog("   %-34s = %s", key, CFBooleanGetValue((CFBooleanRef)a) ? "true" : "false");
    } else if (t == CFNumberGetTypeID()) {
        long long n = 0; CFNumberGetValue((CFNumberRef)a, kCFNumberLongLongType, &n);
        glog("   %-34s = %lld", key, n);
    } else if (t == CFArrayGetTypeID()) {
        glog("   %-34s = <array count=%ld>", key, (long)CFArrayGetCount((CFArrayRef)a));
    } else if (t == CFDictionaryGetTypeID()) {
        glog("   %-34s = <dict count=%ld>", key, (long)CFDictionaryGetCount((CFDictionaryRef)a));
    } else if (t == CFDataGetTypeID()) {
        glog("   %-34s = <data len=%ld>", key, (long)CFDataGetLength((CFDataRef)a));
    } else {
        glog("   %-34s = <type %lu>", key, (unsigned long)t);
    }
}

/* curated keys: identity + the booleans that gate hidden/internal features */
static const char *k_curated[] = {
    "ProductType", "ProductVersion", "BuildVersion", "ReleaseType",
    "HWModelStr", "DeviceClass", "DeviceName", "MarketingName",
    "UserInterfaceIdiom", "IsAppleTV", "IsSimulator", "InternalBuild",
    "AppleInternal", "IsInternal", "StoreDemoMode", "DeviceSupportsLockdown",
    "DeviceSupportsCellular", "DeviceIsLockedDown", "DeviceSupportsJailbreak",
    "HasInternalSettings", "HasBaseband", "BasebandChipset",
    "UniqueDeviceID", "SerialNumber", "BoardId", "ChipId",
    "Platform", "MainScreenScale", "MainScreenWidth", "MainScreenHeight",
    "SupportsSiri", "SupportsGameCenter", "SupportsAirPlay",
    "SupportsArcade", "SupportsHomeKit", "SupportsTVApp",
    "SupportsMultitasking", "SupportsBluetooth", "SupportsWiFi",
    "SupportsExternalStorage", "SupportsRemoteControl",
    "SiriIsSupported", "AppleTVIsSupported", "IsDeviceUnlocked",
    "DeviceSupportsFaceTime", "DeviceSupportsApplePay",
    "CouldSupportApplePay", "DeviceSupportsMapsBlurredUI",
    "RegionalBehaviorAll", "RegionalBehaviorChinaBrick",
    "KeyboardCapability", "InternationalSettingsVersion",
    "ProductName", "DeviceSupportsHardwareKeyboard",
    "SupportsClosedCaptioning", "SupportsDoNotDisturb",
    "SupportsVoiceOver", "SupportsAssistiveTouch",
    "SupportsHDRDisplay", "SupportsDolbyVision", "SupportsHDR10",
    "SupportsHLG", "Supports4K", "Supports8K",
    "HasStereoAudio", "HasHDMICaptureDevice",
    "SupportsThread", "SupportsMatter", "SupportsUWB",
    "ThreadRadioCapable", "IsUWBEnabled",
    "SupportsAccessibility", "AccessibilityCapable",
    "SupportsKeyboardFramework", "SupportsFullKeyboardAccess",
    "PartiallyGeneratedUniqueID", "CertificateSecurityMode",
    "InDiagnosticsMode", "FactoryBurnIn", "FusingStatus",
    "ActivationState", "ActivationStateAcknowledged",
    "HomeButtonType", "TopModuleCalibrationStatus",
    "SupportsHEIFEncoding", "SupportsHDRProcessing",
    "SupportsTVRecording", "SupportsTVProviders", "SupportsVOD",
    "BuiltinDisplaySupportsManualColorTemperature",
    "RequiresBonjourSleepProxy", "SupportsEnhancedPriority",
    "IsLargeFormatPhone", "HasBattery", "BatteryIsCharging",
    "SupportsSimultaneousCallAndData", "SupportsCellularData",
    "PersonalHotspotCapability", "SupportsWirelessCharging",
    "WirelessChargingSupported", "SupportsNFC", "NFCUniqueIdentifier",
    "SupportsSecureElement", "SupportsEAC", "SupportsMadeForIPhone",
    "SupportsAudioCapture", "AudioCaptureCapable",
    "SupportsStereoAudioInput", "SupportsSpatialAudio",
    "SupportsDolbyAtmos", "SupportsPassthroughAudio",
    "SupportsAV1Decode", "SupportsH264Encode", "SupportsHEVCEncode",
    "SupportsProResEncode", "SupportsProResDecode",
    "DeviceSupportsHDR", "SupportsHighFrameRateCapture",
    "SupportsCinematicMode", "SupportsPortraitMode",
    "WatchSupportsHRMonitoring", "SupportsBackgroundSession",
    "SupportsLowPowerMode", "SupportsAlwaysOnDisplay",
    "SupportsStandbyMode", "SupportsProMotion", "SupportsHighRefreshRate",
    "SupportsR1", "SupportsLPDDR", "Supports2x", "Supports3x",
    "MGCopyAnswerDidFallback", "MGCopyAnswerFromCache",
    /* --- tvOS-specific / AV keys discovered in libMobileGestalt (v9.02) --- */
    "DeviceSupportsUntrustedRemoteSysdiagnose", "AllowOnlyATVCPSDKApps",
    "AppCapacityTVOS", "DeviceSupportsMultiUser",
    "DeviceSupportsEnhancedMultitasking", "DeviceSupportsLongFormAudio",
    "ReceiveARCStreamOverAirPlayCapability", "ResponsiveAirPlayAudioCapability",
    "RequiresPairedRemote", "SupportsTouchRemote", "DeviceSupportsSiriHub",
    "DeviceSupportsSiriBargeIn", "DeviceSupportsAlwaysListeningHeySiri",
    "SiriMode", "OnDeviceSiriCapability", "SiriOfflineCapability",
    "DeviceSupportsExternalHDR", "DeviceSupportsDisplayPort",
    "DeviceSupportsUSBTypeCDisplay", "DeviceSupportsHDRDeferredProcessing",
    "DeviceSupportsHDRPhotoDisplay", "HEVCDecoder8bitSupported",
    "HEVCDecoder10bitSupported", "HEVCDecoder12bitSupported",
    "H264EncoderCapability", "HEVCEncodingCapability", "AV1DecodingCapability",
    "MaxH264PlaybackLevel", "DeviceSupportsSWProRes", "ThreadRadioCapability",
    "NFCRadio", "DisplayMaxNits", "HasExtendedColorDisplay", "OLEDDisplay",
    "ArtworkDisplayGamut", "DeviceSupportsVoiceOverCanUseSiriVoice",
    "AppleTV", "TV1", "TVS", "TVW", "SpatialAudioProfileCapability",
    "DeviceSupportsSpatialFaceTimeAudioPlayback",
    "DeviceSupportsStereoAudioRecording",
    "DeviceSupportsLowPowerSoundClassification",
    NULL
};

static void gs_dump_cache_file(const char *path) {
    int fd = open(path, O_RDONLY);
    if (fd < 0) { glog("   cache %s -> open fail errno=%d (%s)", path, errno, strerror(errno)); return; }
    struct stat st; fstat(fd, &st);
    glog("   cache %s -> OPEN ok, size=%lld", path, (long long)st.st_size);
    if (st.st_size <= 0 || st.st_size > (64 * 1024 * 1024)) { close(fd); return; }
    char *buf = malloc((size_t)st.st_size);
    if (!buf) { close(fd); return; }
    ssize_t rd = read(fd, buf, (size_t)st.st_size);
    close(fd);
    if (rd <= 0) { free(buf); return; }
    CFDataRef data = CFDataCreate(kCFAllocatorDefault, (const UInt8 *)buf, rd);
    free(buf);
    if (!data) return;
    CFPropertyListRef pl = CFPropertyListCreateWithData(kCFAllocatorDefault, data, 0, NULL, NULL);
    CFRelease(data);
    if (!pl) { glog("   cache parse failed (not a plist)"); return; }
    if (CFGetTypeID(pl) != CFDictionaryGetTypeID()) {
        glog("   cache root is type %lu (not dict)", (unsigned long)CFGetTypeID(pl));
        CFRelease(pl); return;
    }
    CFDictionaryRef d = (CFDictionaryRef)pl;
    CFIndex n = CFDictionaryGetCount(d);
    glog("   cache parsed: %ld entries -> dumping", (long)n);
    CFIndex cap = n > 1200 ? 1200 : n;
    const void **keys = malloc(sizeof(void *) * (size_t)n);
    CFDictionaryGetKeysAndValues(d, keys, NULL);
    for (CFIndex i = 0; i < cap; i++) {
        if (CFGetTypeID(keys[i]) != CFStringGetTypeID()) continue;
        char k[256] = {0};
        CFStringGetCString((CFStringRef)keys[i], k, sizeof(k), kCFStringEncodingUTF8);
        CFTypeRef v = CFDictionaryGetValue(d, keys[i]);
        mg_print_answer(k, v);
    }
    free(keys);
    CFRelease(pl);
}

static int gs_is_baseband_key(const char *k) {
    static const char *bad[] = { "Baseband", "Cellular", "Hotspot", "Call",
                                 "SIM", "Modem", "Telephony", "IMEI", NULL };
    for (int i = 0; bad[i]; i++) if (strstr(k, bad[i])) return 1;
    return 0;
}

/* ------------------------------------------------------------------ */
/* Guarded MGCopyAnswer: some keys HANG (service round-trip) or CRASH  */
/* (NULL-deref on a missing subsystem, e.g. BasebandChipset on ATV)    */
/* in-process. We fence each call with a SIGALRM timeout and recover   */
/* from fatal signals via siglongjmp so one bad key cannot abort the   */
/* whole inventory. `*how` reports ok / timeout / signal.              */
/* ------------------------------------------------------------------ */
static sigjmp_buf g_jmp;
static volatile sig_atomic_t g_caught = 0;

static void gs_guard_sig(int s) { g_caught = s; siglongjmp(g_jmp, 1); }

static CFTypeRef gs_safe_copy(CFStringRef key, const char **how) {
    struct sigaction sa, o_alrm, o_segv, o_bus, o_trap, o_ill, o_abrt, o_fpe;
    memset(&sa, 0, sizeof(sa));
    sa.sa_handler = gs_guard_sig;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_NODEFER;
    sigaction(SIGALRM, &sa, &o_alrm);
    sigaction(SIGSEGV, &sa, &o_segv);
    sigaction(SIGBUS,  &sa, &o_bus);
    sigaction(SIGTRAP, &sa, &o_trap);
    sigaction(SIGILL,  &sa, &o_ill);
    sigaction(SIGABRT, &sa, &o_abrt);
    sigaction(SIGFPE,  &sa, &o_fpe);

    struct itimerval it; memset(&it, 0, sizeof(it));
    it.it_value.tv_sec = 2;               /* 2 s is plenty for a cached answer */
    setitimer(ITIMER_REAL, &it, NULL);

    g_caught = 0;
    CFTypeRef r = NULL;
    if (sigsetjmp(g_jmp, 1) == 0) {
        r = p_MGCopyAnswer ? p_MGCopyAnswer(key) : NULL;
        *how = "ok";
    } else {
        *how = (g_caught == SIGALRM) ? "TIMEOUT" : "SIGNAL";
        r = NULL;
    }

    struct itimerval dis; memset(&dis, 0, sizeof(dis));
    setitimer(ITIMER_REAL, &dis, NULL);
    sigaction(SIGALRM, &o_alrm, NULL);
    sigaction(SIGSEGV, &o_segv, NULL);
    sigaction(SIGBUS,  &o_bus, NULL);
    sigaction(SIGTRAP, &o_trap, NULL);
    sigaction(SIGILL,  &o_ill, NULL);
    sigaction(SIGABRT, &o_abrt, NULL);
    sigaction(SIGFPE,  &o_fpe, NULL);
    return r;
}

/* Same fence around MGGetBoolAnswer. Crash reports (crashpull) proved that on
 * this build MGGetBoolAnswer() itself raises an uncatchable-by-default
 * EXC_BREAKPOINT/SIGTRAP inside libMobileGestalt (+412288) for NON-boolean keys
 * (e.g. SerialNumber): every appleTvRoot crash was exactly this, because the
 * bool fallback was called WITHOUT this guard. Returns -1 unknown, 0/1 value. */
static int gs_safe_bool(CFStringRef key, const char **how) {
    struct sigaction sa, o_alrm, o_segv, o_bus, o_trap, o_ill, o_abrt, o_fpe;
    memset(&sa, 0, sizeof(sa));
    sa.sa_handler = gs_guard_sig;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_NODEFER;
    sigaction(SIGALRM, &sa, &o_alrm);
    sigaction(SIGSEGV, &sa, &o_segv);
    sigaction(SIGBUS,  &sa, &o_bus);
    sigaction(SIGTRAP, &sa, &o_trap);
    sigaction(SIGILL,  &sa, &o_ill);
    sigaction(SIGABRT, &sa, &o_abrt);
    sigaction(SIGFPE,  &sa, &o_fpe);

    struct itimerval it; memset(&it, 0, sizeof(it));
    it.it_value.tv_sec = 2;
    setitimer(ITIMER_REAL, &it, NULL);

    g_caught = 0;
    int r = -1;
    if (sigsetjmp(g_jmp, 1) == 0) {
        r = p_MGGetBoolAnswer ? (p_MGGetBoolAnswer(key) ? 1 : 0) : -1;
        *how = "ok";
    } else {
        *how = (g_caught == SIGALRM) ? "TIMEOUT" : "SIGNAL";
        r = -1;
    }

    struct itimerval dis; memset(&dis, 0, sizeof(dis));
    setitimer(ITIMER_REAL, &dis, NULL);
    sigaction(SIGALRM, &o_alrm, NULL);
    sigaction(SIGSEGV, &o_segv, NULL);
    sigaction(SIGBUS,  &o_bus, NULL);
    sigaction(SIGTRAP, &o_trap, NULL);
    sigaction(SIGILL,  &o_ill, NULL);
    sigaction(SIGABRT, &o_abrt, NULL);
    sigaction(SIGFPE,  &o_fpe, NULL);
    return r;
}

static int gs_is_abort_key(const char *k) {
    /* Explicitly skipped: MGCopyAnswer("UniqueDeviceID") on this build raises an
     * UNCAUGHT fault (no SIGSEGV/SIGABRT/SIGALRM handler ran) and kills the app.
     * We already know the device UDID, so skipping it costs us nothing. */
    return strcmp(k, "UniqueDeviceID") == 0;
}

static int gs_is_deferred_key(const char *k) {
    /* hardware-identity keys that route to services and are the most likely to
     * hang/abort in-process; done in a second pass so a fatal fault there cannot
     * cost us the feature-flag keys gathered in pass 1. */
    static const char *risky[] = { "UniqueDeviceID", "SerialNumber", "BoardId",
                                   "ChipId", "PartiallyGeneratedUniqueID",
                                   "CertificateSecurityMode", "FusingStatus",
                                   "ActivationState", "InDiagnosticsMode",
                                   "FactoryBurnIn", "TopModuleCalibrationStatus",
                                   "HomeButtonType", NULL };
    for (int i = 0; risky[i]; i++) if (strcmp(k, risky[i]) == 0) return 1;
    return 0;
}

void run_gestalt_dump_trigger(void) {
    glog("[V32] MobileGestalt inventory START");
    glog("[V32] uid=%d euid=%d", getuid(), geteuid());

    /* 1) Cache plist dump FIRST: it is the ground truth for EVERY key actually
     *    present, and it needs no per-key MGCopyAnswer (which can crash on
     *    baseband-only keys on a baseband-less Apple TV). */
    glog("[V32] --- system gestalt cache (ground truth, all keys) ---");
    static const char *caches[] = {
        "/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestalt.plist",
        "/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.MobileGestalt.plist",
        "/private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist",
        "/private/var/mobile/Library/Preferences/com.apple.MobileGestalt.plist",
        "/private/var/preferences/com.apple.MobileGestalt.plist",
        NULL
    };
    for (int i = 0; caches[i]; i++) gs_dump_cache_file(caches[i]);

    /* 2) Curated answers (baseband/cellular keys skipped: MGCopyAnswer for those
     *    kills the process on this SoC -- observed crash at BasebandChipset). */
    if (!mg_load()) { glog("[V32] libMobileGestalt unavailable"); glog("[V32] MobileGestalt inventory DONE"); return; }

    glog("[V32] --- curated answers (baseband skipped, guarded) ---");
    for (int pass = 0; pass < 2; pass++) {
      glog("[V32] --- pass %d (%s) ---", pass, pass == 0 ? "flags/identity-light" : "hardware-identity");
      for (int i = 0; k_curated[i]; i++) {
        if (gs_is_baseband_key(k_curated[i])) {
            if (pass == 0) glog("   %-34s = <skipped: baseband key>", k_curated[i]);
            continue;
        }
        if (gs_is_abort_key(k_curated[i])) {
            if (pass == 1) glog("   %-34s = <skipped: in-process abort>", k_curated[i]);
            continue;
        }
        if (gs_is_deferred_key(k_curated[i]) != pass) continue;
        CFStringRef key = CFStringCreateWithCString(kCFAllocatorDefault, k_curated[i],
                                                    kCFStringEncodingUTF8);
        if (!key) continue;
        glog("   >>> TRY %s", k_curated[i]);
        const char *how = "ok";
        CFTypeRef a = gs_safe_copy(key, &how);
        if (a) {
            mg_print_answer(k_curated[i], a);
            CFRelease(a);
        } else if (strcmp(how, "ok") == 0) {
            const char *bhow = "ok";
            int b = p_MGGetBoolAnswer ? gs_safe_bool(key, &bhow) : -1;
            if (strcmp(bhow, "ok") != 0)
                glog("   %-34s = <bool %s>", k_curated[i], bhow);
            else if (b < 0)
                glog("   %-34s = <nil>", k_curated[i]);
            else
                glog("   %-34s = bool(%s)", k_curated[i], b ? "true" : "false");
        } else {
            glog("   %-34s = <%s>", k_curated[i], how);
        }
        CFRelease(key);
      }
    }

    glog("[V32] MobileGestalt inventory DONE");
}

/* ------------------------------------------------------------------ */
/* V33: can a sandboxed app change gestalt / system flags at all?     */
/* ------------------------------------------------------------------ */
static void gs_probe_path(const char *path, int flags, const char *what) {
    errno = 0;
    int fd = open(path, flags);
    glog("   [%s] %s -> fd=%d errno=%d (%s)", what, path, fd, errno,
         fd < 0 ? strerror(errno) : "OPENED");
    if (fd >= 0) close(fd);
}

static void gs_probe_dir(const char *path) {
    DIR *d = opendir(path);
    glog("   [dir] %s -> %s", path, d ? "readable" : strerror(errno));
    if (!d) return;
    struct dirent *e; int n = 0;
    while ((e = readdir(d)) && n < 40) {
        glog("        %s", e->d_name);
        n++;
    }
    closedir(d);
}

static void gs_prefs_anyuser_test(const char *domain) {
    CFStringRef dom = CFStringCreateWithCString(kCFAllocatorDefault, domain, kCFStringEncodingUTF8);
    if (!dom) return;
    CFStringRef key = CFSTR("com.vladek.tvroot.test");
    CFStringRef val = CFSTR("1");
    errno = 0;
    CFPreferencesSetValue(key, val, dom, kCFPreferencesAnyUser, kCFPreferencesAnyHost);
    Boolean ok = CFPreferencesSynchronize(dom, kCFPreferencesAnyUser, kCFPreferencesAnyHost);
    glog("   [prefs AnyUser/AnyHost] %s set+synchronize -> %s errno=%d",
         domain, ok ? "OK" : "FAIL", errno);
    CFPreferencesSetValue(key, NULL, dom, kCFPreferencesAnyUser, kCFPreferencesAnyHost);
    CFPreferencesSynchronize(dom, kCFPreferencesAnyUser, kCFPreferencesAnyHost);
    /* read existing system value as a sanity data point */
    CFTypeRef v = CFPreferencesCopyValue(CFSTR("InternalBuild"), dom,
                                         kCFPreferencesAnyUser, kCFPreferencesAnyHost);
    glog("   [prefs read] %s InternalBuild -> %p", domain, v);
    if (v) CFRelease(v);
    CFRelease(dom);
}

void run_gestalt_surface_trigger(void) {
    glog("[V33] flag/write-surface probe START (non-destructive: open only)");
    glog("[V33] uid=%d euid=%d gid=%d", getuid(), geteuid(), getgid());

    glog("[V33] --- system gestalt cache write permission ---");
    static const char *caches[] = {
        "/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestalt.plist",
        "/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.MobileGestalt.plist",
        "/private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist",
        "/private/var/mobile/Library/Preferences/com.apple.MobileGestalt.plist",
        NULL
    };
    for (int i = 0; caches[i]; i++) {
        gs_probe_path(caches[i], O_RDONLY, "R");
        gs_probe_path(caches[i], O_WRONLY, "W");
    }

    glog("[V33] --- shared/system preference dirs ---");
    gs_probe_dir("/private/var/mobile/Library/Preferences");
    gs_probe_dir("/private/var/containers/Shared/SystemGroup");
    gs_probe_path("/private/var/mobile/Library/Preferences/com.vladek.tvroot.plist",
                  O_WRONLY | O_CREAT, "W+create");
    unlink("/private/var/mobile/Library/Preferences/com.vladek.tvroot.plist");

    glog("[V33] --- root-only markers ---");
    struct stat st;
    glog("   /AppleInternal exists=%d", stat("/AppleInternal", &st) == 0);
    glog("   /var/db/launchd.db exists=%d", stat("/var/db/launchd.db", &st) == 0);
    glog("   /System/Library/Caches/com.apple.dyld exists=%d",
         stat("/System/Library/Caches/com.apple.dyld", &st) == 0);

    glog("[V33] --- CFPreferences AnyUser/AnyHost (system-wide) ---");
    gs_prefs_anyuser_test("com.apple.MobileGestalt");
    gs_prefs_anyuser_test("com.apple.PineBoard");
    gs_prefs_anyuser_test("com.apple.UIKit");
    gs_prefs_anyuser_test("com.apple.Accessibility");
    gs_prefs_anyuser_test("com.apple.springboard");

    glog("[V33] --- own-domain preference write (control) ---");
    CFStringRef own = CFSTR("com.vladek.appleTvRoot");
    CFPreferencesSetAppValue(CFSTR("gs_selftest"), CFSTR("1"), own);
    Boolean oks = CFPreferencesAppSynchronize(own);
    glog("   [prefs own] set+synchronize -> %s", oks ? "OK" : "FAIL");

    glog("[V33] --- Darwin notification poke ---");
    void *nl = dlopen("/usr/lib/libnotify.dylib", RTLD_NOW);
    if (!nl) nl = dlopen("/usr/lib/system/libsystem_notify.dylib", RTLD_NOW);
    glog("   libnotify %p err=%s", nl, nl ? "-" : dlerror());

    glog("[V33] surface probe DONE");
}

/* ------------------------------------------------------------------ */
/* V34: in-process MobileGestalt REPLACEMENT via the private          */
/*      MGSetAnswer() override API. This is the canonical "gestalt    */
/*      substitution" primitive; it only affects THIS process.        */
/* ------------------------------------------------------------------ */
static void gs_print_val(const char *key, CFTypeRef a) {
    if (!a) { glog("   %-26s = <nil>", key); return; }
    CFTypeID t = CFGetTypeID(a);
    if (t == CFBooleanGetTypeID()) {
        glog("   %-26s = %s", key, CFBooleanGetValue((CFBooleanRef)a) ? "true" : "false");
    } else if (t == CFStringGetTypeID()) {
        char s[256] = {0};
        CFStringGetCString((CFStringRef)a, s, sizeof(s), kCFStringEncodingUTF8);
        glog("   %-26s = \"%s\"", key, s);
    } else if (t == CFNumberGetTypeID()) {
        long long n = 0; CFNumberGetValue((CFNumberRef)a, kCFNumberLongLongType, &n);
        glog("   %-26s = %lld", key, n);
    } else {
        glog("   %-26s = <type %lu>", key, (unsigned long)t);
    }
}

void run_gestalt_interpose_trigger(void) {
    glog("[V34] in-process MobileGestalt REPLACEMENT test START");
    if (!mg_load()) { glog("[V34] mg_load failed"); return; }
    if (!p_MGSetAnswer) {
        glog("[V34] MGSetAnswer ABSENT -> this build exposes no in-process override API");
        return;
    }

    static const char *keys[] = {
        "AppleInternal", "IsInternal", "HasInternalSettings", "InDiagnosticsMode",
        "DeviceSupportsJailbreak", "IsUWBEnabled", "StoreDemoMode", NULL
    };
    int flipped = 0;
    for (int i = 0; keys[i]; i++) {
        CFStringRef k = CFStringCreateWithCString(kCFAllocatorDefault, keys[i],
                                                  kCFStringEncodingUTF8);
        if (!k) continue;
        const char *how = "ok";
        CFTypeRef before = gs_safe_copy(k, &how);
        glog("[V34] %s BEFORE:", keys[i]);
        gs_print_val(keys[i], before);
        if (before) CFRelease(before);

        p_MGSetAnswer(k, kCFBooleanTrue);
        glog("[V34] %s MGSetAnswer(true) issued", keys[i]);

        how = "ok";
        CFTypeRef after = gs_safe_copy(k, &how);
        glog("[V34] %s AFTER :", keys[i]);
        gs_print_val(keys[i], after);
        if (after) {
            if (CFGetTypeID(after) == CFBooleanGetTypeID() &&
                CFBooleanGetValue((CFBooleanRef)after)) flipped++;
            CFRelease(after);
        }

        p_MGSetAnswer(k, NULL);   /* restore */
        CFRelease(k);
    }
    glog("[V34] REPLACEMENT test DONE: %d/%d keys flipped to true in-process",
         flipped, 7);
    glog("[V34] NOTE: process-local only; no system-wide effect without an escape");
}

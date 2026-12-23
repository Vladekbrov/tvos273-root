/*
 * hotd0g.m - tvOS applicability probe for the public "hotd0g" sandbox escape
 * (Simon Muench / lostfnm, GPL-3.0). hotd0g chains:
 *   1. siriactionsd XPC method -[VCVoiceShortcutManagerAccessWrapper
 *      resolveBookmarkData:completion:] (missing allowFileBookmarksAccess check)
 *      -> returns an FPSandboxingURLWrapper carrying a sandbox extension token.
 *   2. a FileProvider path traversal (PhotosFileProvider / LocalStorage fid=) to
 *      walk out of its own tree into /private/var/mobile/Containers|Media|Library.
 *
 * tvOS may not ship siriactionsd / the VoiceShortcuts XPC / those providers at
 * all, in which case the escape cannot apply. This unit is READ-ONLY: it only
 * (a) identifies the host, (b) dlopens the frameworks hotd0g needs, (c) lstat's
 * a few paths, (d) resolves the real XPC protocol symbol, and (e) opens the XPC
 * connection and issues ONE control call (getVoiceShortcutsWithCompletion) to
 * learn whether the daemon exists and replies. It forges nothing and consumes
 * no sandbox extension. Nocturnal elf, 2026.
 */

#import <Foundation/Foundation.h>
#include <stdarg.h>
#include <dlfcn.h>
#include <sys/utsname.h>
#include <sys/sysctl.h>
#include <sys/stat.h>
#include <unistd.h>
#include <errno.h>

extern void tvos_ext_log(const char *s);

static void HLOG(NSString *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    NSString *s = [[NSString alloc] initWithFormat:fmt arguments:ap];
    va_end(ap);
    tvos_ext_log(s.UTF8String ? s.UTF8String : "");
}

/* Minimal local mirror of the daemon's control method, used only if the real
 * VoiceShortcuts.framework protocol cannot be resolved. */
@protocol HOTD0GControl <NSObject>
- (void)getVoiceShortcutsWithCompletion:(void (^)(NSArray *shortcuts, NSError *error))completion;
@end

void run_hotd0g_probe(void) {
    HLOG(@"[HD] ===== hotd0g tvOS applicability probe begin =====");

    /* ---- identity ---- */
    struct utsname u; memset(&u, 0, sizeof(u)); uname(&u);
    NSOperatingSystemVersion v = [NSProcessInfo processInfo].operatingSystemVersion;
    char build[128]; memset(build, 0, sizeof(build)); size_t bl = sizeof(build);
    sysctlbyname("kern.osversion", build, &bl, NULL, 0);
    HLOG(@"[HD] identity machine=%s os=%ld.%ld.%ld build=%s uid=%d pid=%d bundle=%s",
         u.machine, (long)v.majorVersion, (long)v.minorVersion, (long)v.patchVersion,
         build, (int)getuid(), (int)getpid(),
         NSBundle.mainBundle.bundleIdentifier.UTF8String ?: "?");

    /* ---- framework presence ---- */
    const char *fw[] = {
        "/System/Library/PrivateFrameworks/VoiceShortcuts.framework/VoiceShortcuts",
        "/System/Library/PrivateFrameworks/WorkflowKit.framework/WorkflowKit",
        "/System/Library/PrivateFrameworks/LinkServices.framework/LinkServices",
        "/System/Library/PrivateFrameworks/LinkMetadata.framework/LinkMetadata",
        "/System/Library/Frameworks/FileProvider.framework/FileProvider",
    };
    for (int i = 0; i < 5; i++) {
        void *h = dlopen(fw[i], RTLD_NOW);
        const char *err = h ? NULL : dlerror();
        HLOG(@"[HD] dlopen %s -> %s", fw[i], h ? "ok" : (err ? err : "null"));
    }

    /* ---- path presence (stat only; errno=2 => absent or hidden) ---- */
    const char *pp[] = {
        "/usr/libexec/siriactionsd",
        "/System/Library/PrivateFrameworks/VoiceShortcuts.framework",
        "/System/Library/Frameworks/FileProvider.framework",
        "/private/var/mobile/Containers/Data/Application",
        "/private/var/mobile/Media",
        "/private/var/mobile/Library",
    };
    for (int i = 0; i < 6; i++) {
        struct stat st; int r = lstat(pp[i], &st);
        int e = r ? errno : 0;
        HLOG(@"[HD] stat %s -> %s errno=%d uid=%d mode=%o", pp[i], r ? "NO" : "YES",
             e, r ? 0 : (int)st.st_uid, r ? 0 : (unsigned)st.st_mode);
    }

    /* ---- protocol symbol ---- */
    Protocol *real = NSProtocolFromString(@"VCVoiceShortcutManagerXPCInterface");
    HLOG(@"[HD] protocol VCVoiceShortcutManagerXPCInterface = %s", real ? "FOUND" : "absent");

    /* ---- XPC connect + one control call ---- */
    NSXPCConnection *conn =
        [[NSXPCConnection alloc] initWithMachServiceName:@"com.apple.siri.VoiceShortcuts.xpc"
                                                 options:0];
    if (!conn) { HLOG(@"[HD] could not create NSXPCConnection"); HLOG(@"[HD] ===== probe end ====="); return; }

    NSXPCInterface *iface = real ? [NSXPCInterface interfaceWithProtocol:real]
                                 : [NSXPCInterface interfaceWithProtocol:@protocol(HOTD0GControl)];
    HLOG(@"[HD] interface from %s", real ? "REAL protocol" : "local declaration");
    conn.remoteObjectInterface = iface;
    conn.interruptionHandler = ^{ HLOG(@"[HD] !! INTERRUPTED"); };
    conn.invalidationHandler = ^{ HLOG(@"[HD] !! INVALIDATED"); };
    [conn resume];
    HLOG(@"[HD] xpc resume com.apple.siri.VoiceShortcuts.xpc");

    id proxy = [conn remoteObjectProxyWithErrorHandler:^(NSError *e) {
        HLOG(@"[HD] proxy error %@ %ld %@", e.domain, (long)e.code, e.localizedDescription);
    }];

    __block NSNumber *count = nil;
    __block NSString *cerr = nil;
    dispatch_semaphore_t sem = dispatch_semaphore_create(0);
    [proxy getVoiceShortcutsWithCompletion:^(NSArray *shortcuts, NSError *error) {
        if (shortcuts) count = @(shortcuts.count);
        if (error) cerr = [NSString stringWithFormat:@"%@ %ld", error.domain, (long)error.code];
        dispatch_semaphore_signal(sem);
    }];
    BOOL timedOut = dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 8 * NSEC_PER_SEC)) != 0;
    if (timedOut)
        HLOG(@"[HD] CONTROL getVoiceShortcuts -> NO REPLY within 8s  => siriactionsd absent/blocked");
    else
        HLOG(@"[HD] CONTROL getVoiceShortcuts -> count=%@ err=%@  => daemon PRESENT",
             count ?: @"nil", cerr ?: @"none");

    [conn invalidate];
    HLOG(@"[HD] ===== hotd0g tvOS applicability probe end =====");
}

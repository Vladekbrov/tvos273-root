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
 * a few paths, (d) resolves the real XPC protocol symbol, (e) does a
 * bootstrap_look_up for the mach service (existence/visibility oracle), and
 * (f) if reachable, opens the XPC connection via a runtime selector (the
 * compile-time init is __TVOS_PROHIBITED) and issues ONE control call. It forges
 * nothing and consumes no sandbox extension.
 */

#import <Foundation/Foundation.h>
#include <stdarg.h>
#include <dlfcn.h>
#include <sys/utsname.h>
#include <sys/sysctl.h>
#include <sys/stat.h>
#include <unistd.h>
#include <errno.h>
#include <mach/mach.h>

extern void tvos_ext_log(const char *s);
extern kern_return_t bootstrap_look_up(mach_port_t bp, const char *name, mach_port_t *sp);

static void HLOG(NSString *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    NSString *s = [[NSString alloc] initWithFormat:fmt arguments:ap];
    va_end(ap);
    tvos_ext_log(s.UTF8String ? s.UTF8String : "");
}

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

    /* ---- bootstrap_look_up for the mach service: existence/visibility ---- */
    mach_port_t bp = MACH_PORT_NULL, sp = MACH_PORT_NULL;
    kern_return_t bkr = task_get_special_port(mach_task_self(), TASK_BOOTSTRAP_PORT, &bp);
    HLOG(@"[HD] task_get_special_port(BOOTSTRAP) kr=0x%x bp=%#x", bkr, bp);
    mach_port_t sp1 = MACH_PORT_NULL;
    kern_return_t lk = bootstrap_look_up(bp, "com.apple.siri.VoiceShortcuts.xpc", &sp1);
    HLOG(@"[HD] bootstrap_look_up com.apple.siri.VoiceShortcuts.xpc kr=0x%x sp=%#x %s",
         lk, sp1, (lk == KERN_SUCCESS) ? "PRESENT" : "ABSENT/HIDDEN");
    if (sp1 != MACH_PORT_NULL) mach_port_deallocate(mach_task_self(), sp1);

    /* ---- XPC connect via runtime selector (compile-time init is TVOS_PROHIBITED) ---- */
    Class connCls = NSClassFromString(@"NSXPCConnection");
    SEL initSel = NSSelectorFromString(@"initWithMachServiceName:options:");
    if (!connCls) {
        HLOG(@"[HD] NSXPCConnection class absent -> skip XPC control call");
    } else if (![connCls instancesRespondToSelector:initSel]) {
        HLOG(@"[HD] NSXPCConnection does NOT respond to initWithMachServiceName:options: -> skip");
    } else {
        id conn = [[connCls alloc] performSelector:initSel
                                        withObject:@"com.apple.siri.VoiceShortcuts.xpc"
                                        withObject:nil];
        if (!conn) {
            HLOG(@"[HD] runtime initWithMachServiceName returned nil");
        } else {
            NSXPCInterface *iface = real ? [NSXPCInterface interfaceWithProtocol:real]
                                         : [NSXPCInterface interfaceWithProtocol:@protocol(HOTD0GControl)];
            HLOG(@"[HD] interface from %s", real ? "REAL protocol" : "local declaration");
            [(NSXPCConnection *)conn setRemoteObjectInterface:iface];
            [(NSXPCConnection *)conn setInterruptionHandler:^{ HLOG(@"[HD] !! INTERRUPTED"); }];
            [(NSXPCConnection *)conn setInvalidationHandler:^{ HLOG(@"[HD] !! INVALIDATED"); }];
            [(NSXPCConnection *)conn resume];
            HLOG(@"[HD] xpc resume com.apple.siri.VoiceShortcuts.xpc");

            id proxy = [(NSXPCConnection *)conn remoteObjectProxyWithErrorHandler:^(NSError *e) {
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
            BOOL timedOut = dispatch_semaphore_wait(sem,
                dispatch_time(DISPATCH_TIME_NOW, 8 * NSEC_PER_SEC)) != 0;
            if (timedOut)
                HLOG(@"[HD] CONTROL getVoiceShortcuts -> NO REPLY within 8s  => daemon absent/blocked");
            else
                HLOG(@"[HD] CONTROL getVoiceShortcuts -> count=%@ err=%@  => daemon PRESENT",
                     count ?: @"nil", cerr ?: @"none");
            [(NSXPCConnection *)conn invalidate];
        }
    }

    HLOG(@"[HD] ===== hotd0g tvOS applicability probe end =====");
}

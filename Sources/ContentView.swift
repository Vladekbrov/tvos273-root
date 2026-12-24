import SwiftUI

// ============================================================
// tvOS Root — интерфейс под пульт, канонический tvOS-паттерн:
// ВСЕ интерактивные контролы внутри List (гарантированные
// фокус + активация OK + системный зум). Правая колонка —
// чистый дисплей лога + UDP-зеркалирование на ПК.
// Структура намеренно разбита на маленькие @ViewBuilder-секции:
// один большой body не типизируется компилятором SwiftUI.
// ============================================================

// MARK: - C bridge

@_silgen_name("run_vnode_trigger")
func run_vnode_trigger()

@_silgen_name("run_vnode_hot_trigger")
func run_vnode_hot_trigger()

@_silgen_name("run_vnode_crucible_trigger")
func run_vnode_crucible_trigger()

@_silgen_name("run_vmo_trigger")
func run_vmo_trigger()

@_silgen_name("run_apfs_xfield_trigger")
func run_apfs_xfield_trigger()

@_silgen_name("run_decmpfs_trigger")
func run_decmpfs_trigger()

@_silgen_name("run_vnode_link_race")
func run_vnode_link_race()

@_silgen_name("run_spec_revoke_race")
func run_spec_revoke_race()

@_silgen_name("run_vmo_mementry_race")
func run_vmo_mementry_race()

@_silgen_name("run_upl_full_poc")
func run_upl_full_poc()

@_silgen_name("run_hotd0g_escape")
func run_hotd0g_escape()

@_silgen_name("run_upl_trigger")
func run_upl_trigger()

@_silgen_name("run_phystokv_trigger")
func run_phystokv_trigger()

@_silgen_name("run_iokit_trigger")
func run_iokit_trigger()

@_silgen_name("run_avd_trigger")
func run_avd_trigger()

@_silgen_name("run_ave2_trigger")
func run_ave2_trigger()

@_silgen_name("run_encoder_abuse_trigger")
func run_encoder_abuse_trigger()

@_silgen_name("run_iokit_sweep_trigger")
func run_iokit_sweep_trigger()

@_silgen_name("run_iosurface_probe_trigger")
func run_iosurface_probe_trigger()

@_silgen_name("run_avd_ave_race_trigger")
func run_avd_ave_race_trigger()

@_silgen_name("run_codec_confusion_trigger")
func run_codec_confusion_trigger()

@_silgen_name("run_vnode_crucible_plus_trigger")
func run_vnode_crucible_plus_trigger()

@_silgen_name("run_vnode_rmdir_window_trigger")
func run_vnode_rmdir_window_trigger()

@_silgen_name("run_vnode_soak_trigger")
func run_vnode_soak_trigger()

@_silgen_name("run_vnode_suspend_saturation_trigger")
func run_vnode_suspend_saturation_trigger()

@_silgen_name("run_m2s_probe_trigger")
func run_m2s_probe_trigger()

@_silgen_name("run_upl_race_trigger")
func run_upl_race_trigger()

@_silgen_name("run_avd_inprocess_trigger")
func run_avd_inprocess_trigger()

@_silgen_name("run_ave_cbp0_probe_trigger")
func run_ave_cbp0_probe_trigger()

@_silgen_name("run_avd_145441_trigger")
func run_avd_145441_trigger()

@_silgen_name("run_audioqueue_probe_trigger")
func run_audioqueue_probe_trigger()

@_silgen_name("run_m2s_matrix_trigger")
func run_m2s_matrix_trigger()

@_silgen_name("run_version_audit_trigger")
func run_version_audit_trigger()

@_silgen_name("run_avd_surgical_trigger")
func run_avd_surgical_trigger()

@_silgen_name("run_decmpfs_leak_trigger")
func run_decmpfs_leak_trigger()

@_silgen_name("run_fileread_probe_trigger")
func run_fileread_probe_trigger()

@_silgen_name("run_hidden_surface_trigger")
func run_hidden_surface_trigger()

@_silgen_name("run_hidden_scheme_open_trigger")
func run_hidden_scheme_open_trigger()

@_silgen_name("run_dyld_dump_trigger")
func run_dyld_dump_trigger()

@_silgen_name("run_fs_dump_trigger")
func run_fs_dump_trigger()

@_silgen_name("run_fs_probe_trigger")
func run_fs_probe_trigger()

@_silgen_name("run_3d_importer_trigger")
func run_3d_importer_trigger()

@_silgen_name("run_audio_file_trigger")
func run_audio_file_trigger()

@_silgen_name("run_car_probes_trigger")
func run_car_probes_trigger()

@_silgen_name("run_avd_dual_violator_trigger")
func run_avd_dual_violator_trigger()

@_silgen_name("run_ave2_assert_trigger")
func run_ave2_assert_trigger()

@_silgen_name("run_priv_surface_recon")
func run_priv_surface_recon()

@_silgen_name("run_vnode_reclaim_oracle")
func run_vnode_reclaim_oracle()

@_silgen_name("run_vnode_reclaim_race2")
func run_vnode_reclaim_race2()

@_silgen_name("run_vnode_reclaim_race3")
func run_vnode_reclaim_race3()

@_silgen_name("run_m2scaler_method_enum")
func run_m2scaler_method_enum()

@_silgen_name("run_m2scaler_signature_sweep")
func run_m2scaler_signature_sweep()

@_silgen_name("run_m2scaler_fine_sweep")
func run_m2scaler_fine_sweep()

@_silgen_name("run_m2scaler_abi4_sweep")
func run_m2scaler_abi4_sweep()

@_silgen_name("run_m2scaler_content_probe")
func run_m2scaler_content_probe()

@_silgen_name("run_m2scaler_opcode_sweep")
func run_m2scaler_opcode_sweep()

@_silgen_name("run_mach_service_recon")
func run_mach_service_recon()

@_silgen_name("run_mach_extended_recon")
func run_mach_extended_recon()

@_silgen_name("run_mach_xpc_probe")
func run_mach_xpc_probe()

@_silgen_name("run_ave2_config_ladder_trigger")
func run_ave2_config_ladder_trigger()

@_silgen_name("run_carrier_dropzone_trigger")
func run_carrier_dropzone_trigger()

@_silgen_name("run_gestalt_dump_trigger")
func run_gestalt_dump_trigger()

@_silgen_name("run_gestalt_surface_trigger")
func run_gestalt_surface_trigger()

@_silgen_name("run_gestalt_interpose_trigger")
func run_gestalt_interpose_trigger()

@_silgen_name("run_gestalt_set_sink")
func run_gestalt_set_sink(_ spec: UnsafePointer<CChar>)

@_silgen_name("run_cve273_battery_trigger")
func run_cve273_battery_trigger()

@_silgen_name("run_ave2_delta_auto")
func run_ave2_delta_auto()

@_silgen_name("run_ave2_ntl_auto")
func run_ave2_ntl_auto()

@_silgen_name("tvos_request_stop")
func tvos_request_stop()

@_silgen_name("tvos_log_set_sink")
func tvos_log_set_sink(_ spec: UnsafePointer<CChar>)

@_silgen_name("tvos_log_swift")
func tvos_log_swift(_ message: UnsafePointer<CChar>) {
    let s = String(cString: message)
    AppState.shared.appendLog(s)
}

@_silgen_name("tvos_ext_log")
func tvos_ext_log(_ message: UnsafePointer<CChar>)

// MARK: - State

struct LogEntry: Identifiable {
    let id = UUID()
    let text: String
}

enum Phase: Equatable {
    case idle
    case running(String, Date)
    case done(String)

    var isRunning: Bool { if case .running = self { return true }; return false }
    var runningName: String? { if case let .running(n, _) = self { return n }; return nil }
}

final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var logs: [LogEntry] = []
    @Published var phase: Phase = .idle
    @Published var autoscroll: Bool = true
    var gestaltAutoran: Bool = false

    private let maxLogs = 1000

    func appendLog(_ text: String) {
        DispatchQueue.main.async {
            self.logs.append(LogEntry(text: text))
            if self.logs.count > self.maxLogs {
                self.logs.removeFirst(self.logs.count - self.maxLogs)
            }
        }
    }

    func start(_ name: String, _ block: @escaping () -> Void) {
        guard !phase.isRunning else { return }
        phase = .running(name, Date())
        appendLog("[*] \(name) — старт (выполняется в фоне)")
        DispatchQueue.global(qos: .userInitiated).async {
            block()
            DispatchQueue.main.async {
                self.phase = .done(name)
                self.appendLog("[i] \(name) — прогон завершён. Оракул: kernel panic / Device Logs в Xcode")
            }
        }
    }

    func requestStop() {
        guard phase.isRunning else { return }
        tvos_request_stop()
        appendLog("[!] запрошена остановка — триггер сорвётся на следующей итерации")
    }

    func clearLogs() {
        DispatchQueue.main.async { self.logs.removeAll() }
    }
}

// MARK: - Presentation helpers

private func logTint(_ s: String) -> Color {
    if s.hasPrefix("[+]") || s.contains("PANIC") { return .green }
    if s.hasPrefix("[-]") || s.hasPrefix("[!]") { return .yellow }
    if s.hasPrefix("[i]") || s.hasPrefix("[*]") { return .cyan }
    return .white
}

private func fmtElapsed(_ secs: Int) -> String {
    String(format: "%02d:%02d", secs / 60, secs % 60)
}

private struct Chip: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.caption2.weight(.heavy))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .foregroundColor(color)
            .background(Capsule().fill(color.opacity(0.16)))
            .overlay(Capsule().strokeBorder(color.opacity(0.5), lineWidth: 1))
    }
}

private struct VectorRowLabel: View {
    let title: String
    let subtitle: String
    let isRunning: Bool
    let isEnabled: Bool

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if isRunning {
                Chip(text: "ИДЁТ", color: .orange)
            } else if isEnabled {
                Chip(text: "ГОТОВ", color: .gray)
            } else {
                Chip(text: "ЗАНЯТ", color: .red.opacity(0.8))
            }
        }
        .padding(.vertical, 10)
        .opacity(isEnabled || isRunning ? 1.0 : 0.45)
    }
}

// MARK: - Main view ( decomposed: each section is its own builder )

struct ContentView: View {
    @StateObject private var app = AppState.shared
    @AppStorage("logSink") private var logSink: String = ""

    private struct Vec {
        let title: String
        let subtitle: String
        let run: () -> Void
    }

    private let vectors: [Vec] = [
        Vec(title: "V79. MobileGestalt full inventory",
            subtitle: "Полный разбор gestalt: curated-ключи (identity + внутренние флаги) через MGCopyAnswer/MGGetBoolAnswer + парсинг системного кэша gestalt (ВСЕ ключи и значения, что есть на устройстве). Read-only. Ядро задачи «замена gestalt / включить флаги»: даёт полный список реальных ключей.",
            run: run_gestalt_dump_trigger),
        Vec(title: "V80. Gestalt/flag write-surface",
            subtitle: "Проба путей записи (без деструктива — только вердикты open/errno): кэш gestalt (R/W), системные Preferences-домены, CFPreferences AnyUser/AnyHost, /AppleInternal, libnotify. Отвечает, можно ли поменять гештальт/флаги из песочницы, и что придётся взять через sandbox-escape.",
            run: run_gestalt_surface_trigger),
        Vec(title: "V78. Sandbox filesystem read-surface map",
            subtitle: "V77 follow-up: how far does the sandbox read surface go? Stats/opens a broad list of security-relevant paths — daemon executables (rapportd, mDNSResponder, airplayd, mediaserverd, sharingd...), on-disk frameworks, LaunchDaemon plists, crash logs — and streams any readable file <=80MB over TCP. If daemon binaries are readable we get the ACTUAL AirPlay/rapportd/companiond code; if plists/crashlogs are readable we gain a new intel channel.",
            run: run_fs_probe_trigger),
        Vec(title: "V77. FS recon + dyld cache/symbols exfil",
            subtitle: "V76 follow-up: enumerates the dyld cache directories (Caches/com.apple.dyld, /System/Library/dyld, Cryptex paths), dumps any readable shared-cache/.symbols/.map files, then streams a broader image set (all PrivateFrameworks/usr-lib dylibs) so the PC gets a near-complete tvOS userland mirror WITH symbol tables. Answers: can the sandbox read the real dyld cache, and do we finally get symbols for the extracted binaries?",
            run: run_fs_dump_trigger),
        Vec(title: "V76. tvOS binary dump (dyld shared cache)",
            subtitle: "BLOCKER-BREAKER: every process maps the dyld shared cache, so this streams the ACTUAL 24K5286g userland images (AirPlay*/Rapport/Companion/MediaRemote/CoreMedia/libxpc/libsystem_kernel/...) straight out of our own address space over TCP to the PC. Also probes the on-disk shared cache file and dlopen of private frameworks. Gives us real tvOS binaries to reverse at last.",
            run: run_dyld_dump_trigger),
        Vec(title: "V75. Internal-flag decode + hidden-scheme open",
            subtitle: "V74 follow-up: decodes the CFBoolean MobileGestalt flags (InternalBuild/StoreDemoMode/SigningFuse/AppleInternal/IsInternalBuild/InternalInstall) and issues a REAL UIApplication openURL: for diagnostics:// diags:// com.apple.TVSearch:// itms-apps:// — logs canOpen + openURL result. Confirms whether the privileged Diagnostics surface is actually reachable from a sideloaded app.",
            run: run_hidden_scheme_open_trigger),
        Vec(title: "V74. Hidden-surface reachability",
            subtitle: "Firmware is appletvos27.3.internal (Apple-internal SDK). From our sandbox: MobileGestalt internal-build flags (AppleInternal/IsInternalBuild/StoreDemoMode/ReleaseType), LSApplicationWorkspace hidden-app enumeration, and hidden URL-scheme reachability (diagnostics:// diags:// airplay:// ...). If reachable -> privileged Apple-internal/Diagnostics surface is exposed to a sideloaded app.",
            run: run_hidden_surface_trigger),
        Vec(title: "V73. Sandbox file-read sweep",
            subtitle: "Can the sideloaded app read files OUTSIDE its container? Probes /usr/libexec/rapportd, /usr/sbin/mDNSResponder, CrashReporter logs, dyld cache, frameworks: stat/open/read + first bytes. If READABLE -> we get a tvOS binary for trigger crafting and/or the missing crash-log channel. Unblocks the LAN campaign.",
            run: run_fileread_probe_trigger),
        Vec(title: "V70. Version audit (C8 liveness)",
            subtitle: "Runtime framework versions (ColorSync / AudioToolbox / TCC / ImageIO / ModelIO / AVFoundation) vs the 27.3 fix wave. PRE-FIX = the C1-C5/C7 in-process+daemon cluster is LIVE on this beta; then carriers become worth building. Also probes libusd_ms (Ptex/USD reachability).",
            run: run_version_audit_trigger),
        Vec(title: "V71. decmpfs leak probe (132470)",
            subtitle: "CVE-2026-132470/112411: crafted com.apple.decmpfs xattr (2 layouts x 4 algo ids, hand-built zlib-STORED blob + adler32) + read-back + kernel-VA qword scan. If beta decompressor is pre-fix, the read leaks kernel heap bytes = KASLR/heap pointers (chain-fuel leak).",
            run: run_decmpfs_leak_trigger),
        Vec(title: "V72. AudioQueue capacity probe (132350)",
            subtitle: "CVE-2026-132350: public AudioQueue API, client-supplied size > server capacity. Server OOB read => daemon/kernel leak. Reports status/health differences; server-side crash => memory-safety signal.",
            run: run_audioqueue_probe_trigger),
        Vec(title: "V69. hotd0g sandbox escape",
            subtitle: "PUBLIC 0-day (lostfnm/hotd0g, GPL-3.0), unfixed on 27.3: siriactionsd resolveBookmarkData (missing allowFileBookmarksAccess) returns an FPSandboxingURLWrapper + sandbox token for a caller bookmark -> read/write /var/mobile/{Containers,Media,Library}. Probe confirmed VoiceShortcuts.framework + real protocol + daemon reply on tvOS. Now drives hd_connect + hd_grant on denied paths; watch false->true access flip",
            run: run_hotd0g_escape),
        Vec(title: "V68. FULL UPL copyout PoC",
            subtitle: "EXTRA_02_UPL_UAF_PATH §4 shape: A mach_vm_read_overwrite + B Mach IPC OOL mach_msg (the phase V16 skipped) + C vm_copy, all racing vm_deallocate/mach_vm_deallocate churn; pattern 0x4141414141414141 + verifier. Exact kr logged for every primitive (reachability). Oracle: panic naming vm_upl* / reboot => positive; anom>0 = stale write",
            run: run_upl_full_poc),
        Vec(title: "V67. vm_object mementry race",
            subtitle: "TARGETED: static caller-walk shows beta vm_object.c @0xa07909c is reached from vm_object_deallocate <- mach_make_memory_entry_64 (app-callable mach trap). Drives memory-entry create/destroy racing region munmap (8 threads, 20 s). Oracle: PANIC/REBOOT => hit; counters => reachability",
            run: run_vmo_mementry_race),
        Vec(title: "V47. AVE2 delta auto",
            subtitle: "beta-live фиксы 27.3: iLayerID<iLayerNum (132490/132485) + CBP0 count*size (145426) + non-contiguous frame — через штатный VideoToolbox; оракул = panic/ANOMALY",
            run: run_ave2_delta_auto),
        Vec(title: "V66. spec_vnops revoke-wait race",
            subtitle: "Release spec_vnops.c adds atomic bit-clear (ldclr) + conditional wakeup in the special-vnode revoke path; beta only zeroes fields. Drive via pty (/dev/ptmx master+slave): revoke()/close/reopen + read/write churn. PANIC/REBOOT => hit; errno log shows sandbox reachability",
            run: run_spec_revoke_race),
        Vec(title: "V65. vnode_link_lock suspend-race (132409)",
            subtitle: "Race link/rename/unlink/lstat on a hot vnode against vnode teardown (mass create+unlink, open/close churn). beta vfs_subr.c:vnode_link_lock lacks the release 'vnode_link_lock_suspended' (vp+0x58) wait + PAC owner store (vp+0x68). PANIC/REBOOT => race hit; no-panic => silent UAF (oracle cannot confirm)",
            run: run_vnode_link_race),
        Vec(title: "V64. decmpfs decode + snapshot-fault",
            subtitle: "Structured decmpfs header ('cmpf', type 3..0x10a, size mismatch) + ResourceFork on one file, UF_COMPRESSED, forced read+mmap decode; plus clone compressed file, grow src, fault clone beyond snapshot size (132470 / vmo_snapshot)",
            run: run_decmpfs_trigger),
        Vec(title: "V63. APFS xfield overflow (113928)",
            subtitle: "APFS jobj xfield u16 cap: large/many xattrs + huge dir name blob + many hardlinks; panic/reboot => OOB write (beta 24K5286g lacks the release >0xffff guard)",
            run: run_apfs_xfield_trigger),
        Vec(title: "V62. XPC message probe",
            subtitle: "подключаемся к ~29 достижимым сервисам и шлём пустой xpc-dict (таймаут 2с): DICT=открыт, ERROR=отказ; определяем рабочие каналы песочницы",
            run: run_mach_xpc_probe),
        Vec(title: "V61. Mach extended recon",
            subtitle: "добиваем карту достижимых Mach-сервисов (~140 имён, tvOS-специфика); логируем только FOUND",
            run: run_mach_extended_recon),
        Vec(title: "V60. Mach service recon",
            subtitle: "bootstrap_look_up по ~90 daemon'ам (tvOS/AirPlay/media) + census портов задачи: ищем достижимый сервис как новую attack-surface",
            run: run_mach_service_recon),
        Vec(title: "V59. M2Scaler opcode sweep",
            subtitle: "sel10 opcode enum 0..15 + лейны 1/2 принятых op; границы sel7(handle)/sel9; ищем валидный opcode с полем размера",
            run: run_m2scaler_opcode_sweep),
        Vec(title: "V58. M2Scaler content probe",
            subtitle: "меняем 8-байтовые лейны struct внешних методов (sel1/7/8/9/10) экстремумами, ловим смену kr => какие поля метод реально использует; sel10(kr=0) главный кандидат",
            run: run_m2scaler_content_probe),
        Vec(title: "V57. M2Scaler 4-D ABI",
            subtitle: "полный свип 4 полей диспетчера (scalarIn x scalarOut x structIn x structOut): точная сигнатура каждого селектора внешнего метода",
            run: run_m2scaler_abi4_sweep),
        Vec(title: "V56. M2Scaler fine sweep",
            subtitle: "isz шагом 8 от 0 до 0x1000 при ic 0..3: первая комбинация != BadArgument => сигнатура внешнего метода (классический IOExternalMethodDispatch сверяет точный размер)",
            run: run_m2scaler_fine_sweep),
        Vec(title: "V55. M2Scaler ABI sweep",
            subtitle: "селекторы 0..15 x (scalarCount 0..8) x (structSize 0..0x400): первая комбинация != BadArgument => сигнатура внешнего метода",
            run: run_m2scaler_signature_sweep),
        Vec(title: "V54. M2Scaler method enum",
            subtitle: "единственная открытая дверь (V50 kr=0): перебор селекторов внешних методов AppleM2ScalerCSCDriver (scalar+struct, types 0..3); логируем callable",
            run: run_m2scaler_method_enum),
        Vec(title: "V53. reclaim + mem pressure",
            subtitle: "V52-гонка + потоки давления (mmap 128MB/протуч/madvise FREE) => vnlru реально suspend'ит vnode под link/rename; oracle магия+nlink; panic=>hit",
            run: run_vnode_reclaim_race3),
        Vec(title: "V52. vnode reclaim race2",
            subtitle: "rotating H: create+link+unlink(H) делает vnode реклеймабельным, параллельные link/rename резолвят его; churn давит vnode-кэш; oracle = магия+nlink; panic=>hit",
            run: run_vnode_reclaim_race2),
        Vec(title: "V51. vnode reclaim oracle",
            subtitle: "гонка namecache/link против реклайма vnode (churn 8 + racer 4, 45s) + silent-UAF oracle (магия файла + st_nlink): anomaly>0 = тихая UAF",
            run: run_vnode_reclaim_oracle),
        Vec(title: "V50. PRIV-SURFACE recon",
            subtitle: "beta/dev shortcut: uid/csflags/entitlements, task_for_pid(1,52,...), host priv ports, sandbox path probes, IOKit open-sweep (kr=0 = открытая дверь)",
            run: run_priv_surface_recon),
        Vec(title: "V29d. AVE2 direct door FIXED",
            subtitle: "прямой IOConnect к AppleAVE2Driver в обход VT-гейта: resolve IOKit + step-логи + recon sel0..8 + lifecycle(IO_Open/Prepare/Start) + IO_Process sel8 foveation; оракул = kr-дивергенция/panic",
            run: run_ave2_assert_trigger),
        Vec(title: "V48. AVE2 NTL PoC",
            subtitle: "CVE-2026-112705 exact PoC: hvc1 x8 groom + idx4 EncoderUsage=1 & NumberOfTemporalLayers 20066(control)/20067(trigger) → OOB write @object+0x18000; оракул = panic/reboot",
            run: run_ave2_ntl_auto),
        Vec(title: "V1c. Same-Name Crucible",
            subtitle: "CVE-2026-132409: ВЕСЬ контент на одном имени X — link/rename + unlink-лоб + holder + closer + suspender · ~90 c",
            run: run_vnode_crucible_trigger),
        Vec(title: "V1b. HotLink × Suspend",
            subtitle: "точечная механика fix-диффа: hot inode + 1024 hardlinks + clonefile-suspend · ~60 c",
            run: run_vnode_hot_trigger),
        Vec(title: "V1. Vnode link-lock UAF",
            subtitle: "fan-out: 64 слота, гонка holder×recycler (CVE-2026-132409) · ~60 c",
            run: run_vnode_trigger),
        Vec(title: "V2. Vmo-snapshot UAF",
            subtitle: "clonefile + ftruncate + stale-size mmap fault",
            run: run_vmo_trigger),
        Vec(title: "V3. UPL retype",
            subtitle: "vm_upl_sk_retype_back kalloc-конфузия",
            run: run_upl_trigger),
        Vec(title: "V4. phystokv probe",
            subtitle: "clonefile page proxy",
            run: run_phystokv_trigger),
        Vec(title: "V5. IOKit sweep",
            subtitle: "заглушка: IOKit-заголовки отсутствуют в tvOS SDK",
            run: run_iokit_trigger),
        Vec(title: "V6. AppleAVD work-table",
            subtitle: "CVE-2026-145441: 4 носителя (вкл. high-slice 1280×720 ×64 slices) × структурные мутации → VTDecompression",
            run: run_avd_trigger),
        Vec(title: "V7. AVE2/AVD client chaos",
            subtitle: "поведенческий зонд: lifecycle-гонки сессий (30k за 60 c — ядро держит)",
            run: run_ave2_trigger),
        Vec(title: "V8. Encoder abuse",
            subtitle: "энкодер ЖИВ (create=0): свойства-хаос + неперекрывающиеся PTS + mid-stream abort + 4-way contention (145426/132490-классы)",
            run: run_encoder_abuse_trigger),
        Vec(title: "V9. Raw IOKit sweep",
            subtitle: "AVE2/AVD/AGX/IOSurface user clients напрямую: селекторы 0..64 + crafted structs + open/close-гонка + stale-хендлы",
            run: run_iokit_sweep_trigger),
        Vec(title: "V10a. IOSurface notify probe",
            subtitle: "CVE-2026-112477-семейство: достижимость SetSurfaceNotify/RemoveNotify из песочницы + переиспользование ID (без гонки)",
            run: run_iosurface_probe_trigger),
        Vec(title: "V11. AVD/AVE race battery",
            subtitle: "Гонки по отпечаткам release-валидаторов AVE2: feeder-vs-killer (client-die), undrained-stop, DPB-flood без дренажа, взаимное уничтожение пар сессий",
            run: run_avd_ave_race_trigger),
        Vec(title: "V12. AVD codec confusion",
            subtitle: "Декодер-сторона: дескриптор сессии ≠ дескриптор буфера (avc1/hvc1 крест-накрест), midstream-переключение кодека, аномалии size/pts — против release-валидатора buffer/session codec",
            run: run_codec_confusion_trigger),
        Vec(title: "V13. Crucible+ (vnode, 180 c)",
            subtitle: "CVE-2026-132409: четыре новых рычага поверх фона V1c — renamex-swap имён, pager-давление (truncate/pwrite/fdatasync), setattr-шторм, readdir- contence каталога",
            run: run_vnode_crucible_plus_trigger),
        Vec(title: "V14. rmdir suspend-window (120 c)",
            subtitle: "ТОЧНАЯ механика CVE-2026-132409: rmdir(2048×._NNNNN+keep) держит vnode_suspend окно; гонки unlink/rename/RENAME_SWAP бьют link-lock без VL_SUSPENDED-гейта; probe на leaked suspend",
            run: run_vnode_rmdir_window_trigger),
        Vec(title: "V14b. Suspend-марафон (600 c)",
            subtitle: "То же окно, 10-минутная сессия — для марафона: вероятность UAF растёт с числом активаций (Milions окон/час). Жмите повторно сколько угодно",
            run: run_vnode_soak_trigger),
        Vec(title: "V15. M2S/IOSurfaceAccel probe",
            subtitle: "Kernel OOB-write кандидат: IOSurfaceAcceleratorClient из песочницы, sel1 TransformSurfaceData 0x1b0, compressed-tile поверхности (CompressionType=3/AddressFormat=5); маяки 0x2c2/0x2c1/0x2d1",
            run: run_m2s_probe_trigger),
        Vec(title: "V16. UPL race battery (60 c)",
            subtitle: "Живой в бете UPL-путь (фикс vm_upl_sk_retype_back отсутствует): read/write/copy-гонки против churn-dealloc регионов + UBC read-vs-truncate; gen-верификатор stale-writes",
            run: run_upl_race_trigger),
        Vec(title: "V17. AVD in-process torture",
            subtitle: "CVE-2024-27804 методология: VTApplyRestrictions(1) (декод в наш процесс), baseline-корм, mid-stream PS-swap мутанты, async-декод + мгновенный invalidate сэмплов/сессии",
            run: run_avd_inprocess_trigger),
        Vec(title: "V18. AVE2 CBP0 knob probe",
            subtitle: "CVE-2026-145426 (механика proven): ищем knob пары count/size — StaticAreaCBP0Cntr/RCMode/SVENumprops + CVBuffer-attachments c P-кандидатами 0x121..0x10000, encode-ячейки; при product≥0x481 — линейная запись в куче",
            run: run_ave_cbp0_probe_trigger),
        Vec(title: "V19. AVD 145441 battery",
            subtitle: "TOЧНАЯ мишень: slice-size-patch fn без window-контроля в бете; lying-PMT TS carriers + descriptor-swap + in-process async churn x30; оракул panic/ips",
            run: run_avd_145441_trigger),
        Vec(title: "V20. AudioQueue capacity probe",
            subtitle: "CVE-2026-132350: mAudioDataByteSize>capacity через публичное поле — daemon-side OOB read (LEAK-звено); оракул OSStatus 0xfffefb81-дифференциал + здоровье демона",
            run: run_audioqueue_probe_trigger),
        Vec(title: "V21. M2S record matrix",
            subtitle: "M2S_F5084_RECEIPT: sel 0..15 × нативные размеры (record #8 = 8 байт, не пробовался); полный словарь kr; UNGATED-флаг вне стены 0x2c2/2c7/2f0",
            run: run_m2s_matrix_trigger),
        Vec(title: "V22. Version audit (C8)",
            subtitle: "Рантайм-версии ColorSync/AudioToolbox/TCC/ImageIO/ModelIO/libusd vs фикс-волна: PRE-FIX = кластер C1-C5/C7 ЖИВ на бете; решает, какие carriers вообще актуальны",
            run: run_version_audit_trigger),
        Vec(title: "V23. AVD surgical carriers",
            subtitle: "Самопроверенные байт-патчи (maxref-дивергенция SPS / level 90/30 / tiles 2×1) × match+swap дескрипторы; ось A1/A2 от variant-отряда в проде",
            run: run_avd_surgical_trigger),
        Vec(title: "V24. decmpfs leak probe",
            subtitle: "CVE-2026-132470/112411: crafted com.apple.decmpfs xattr (2 раскладки × 4 алгоритма, zlib-stored blob) + read + kernel-VA-скан выхода; j255 kernel-side компоненты dead/identical → щуп userspace-компонента",
            run: run_decmpfs_leak_trigger),
        Vec(title: "V25. 3D-import carriers (SceneKit)",
            subtitle: "CVE-2026-132305/113973/132386/113977: usdz blend-shape count-mismatch (3→6→8) + dae 32-bit count-wrap + pranges>0xffff + particle-count >= 2^32 через KVC; dlopen-проба SceneKit/RealityKit/ModelIO",
            run: run_3d_importer_trigger),
        Vec(title: "V26. apac/CAF carriers",
            subtitle: "CVE-2026-132349: crafted CAF (apac 4ch desc + junk frames ×2, lpcm-контроль) через AVAudioFile; внешний гейт apac-конвейера перед глубоким APAC metadata-тестом",
            run: run_audio_file_trigger),
        Vec(title: "V27. CoreUI .car probes",
            subtitle: "CVE-2026-132400/132401/132403/132511: три синтетических Assets.car (geometry-liar / rendition_length 0xFFFFFFF0 / DWAR-declared +0x8000) через динамический CoreUI CUICatalog; writer верифицирован on-device на iOS 27.2",
            run: run_car_probes_trigger),
        Vec(title: "V28. AVD dual-violator",
            subtitle: "Foveation-матрица против названных гейтов: validateFields enum {2,3,5} + patchSliceDataSize bounds (145441); одиночные байт-флипы у V23-якорей (0x09/0x2f/0x31/0x51), атрибуция по тегам",
            run: run_avd_dual_violator_trigger),
        Vec(title: "V29. AVE2 assert-violator",
            subtitle: "f673 release-ассерты (iLayerNum/iLastFrameNumber/iBase-sRect): дверь AppleAVE2Driver, IO_Process sel8 in 0x30 (V29b-коррекция); lifecycle-лесенка + нарушители layer/sequence/signedness; оракул = kr-vocabulary divergence",
            run: run_ave2_assert_trigger),
        Vec(title: "V30. AVE2 Config ladder",
            subtitle: "V29c-кодификация: cfg-store-блок Config питается из входных qword 0x28/0x30 -> варианты {MAX,2,5,{2,5}} × ProcKr-baseline после каждого; дивергенция = layer-номера cfg-кормлены",
            run: run_ave2_config_ladder_trigger),
        Vec(title: "V31. Carrier dropzone",
            subtitle: "HTTP-доставка новых карридеров без пересборки: manifest.txt + файлы с ПК (tools/lancarry_server.py), фид по расширению (.car→CoreUI, .caf→AVAudioFile, .usdz/.dae→SceneKit); sink = поле «Сетевой лог»",
            run: run_carrier_dropzone_trigger),
        Vec(title: "V32. 27.3-delta battery",
            subtitle: "CVE-карта advisory 27.3 (фиксы отсутствуют в бете): A) AVE2 матрица валидации (codec×пиксельформат 8/10-bit×dims×PTL level→6.2×property-легенды + non-contiguous pts + undrained-abort) 145426/132490/132485; C) IOHIDFamily 113927; D) AMFI 132369; E) APFS 113928; B) Compression — безопасный sanity (132470 ядро→V24); F) vnode suspend-window race (132409 family). Оракул: panic=write/UAF, ANOMALY=инфолик",
            run: run_cve273_battery_trigger),
        Vec(title: "V33. vnode suspend saturation",
            subtitle: "усиленная V14 (ортогонально батарее): 4 жертвы (2048×._NNNNN+keep), 32 гонщика с изолированными ролями rename / RENAME_SWAP / mixed / vnode-reclaim над suspended-каталогом, 240 c. CVE-2026-132409 family (vnode link-lock без VL_SUSPENDED-гейта). Оракул: panic=UAF, LEAKED SUSPEND / PROBE TIMEOUT=дыра",
            run: run_vnode_suspend_saturation_trigger),
    ]

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.06)
                .ignoresSafeArea()
            VStack(spacing: 0) {
                headerBar
                HStack(alignment: .top, spacing: 22) {
                    sideMenu
                        .frame(width: 470)
                    logColumn
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 64)
            .padding(.top, 44)
            .padding(.bottom, 32)
        }
        .onAppear {
            tvos_log_set_sink(logSink)
            tvos_ext_log("V901-MARKER onAppear build=v9.01")
            // Inject the UDP sink into the C module explicitly (its own
            // CFPreferences lookup used the bare bundle id, which misses the
            // "<bundleid>.<TEAMID>" sideload domain and left the sink disabled).
            logSink.withCString { run_gestalt_set_sink($0) }
            if !app.gestaltAutoran {
                app.gestaltAutoran = true
                tvos_ext_log("V900-MARKER start")
                run_gestalt_surface_trigger()
                tvos_ext_log("V96-MARKER surface returned")
                run_gestalt_dump_trigger()
                tvos_ext_log("V96-MARKER dump returned")
                run_gestalt_interpose_trigger()
                tvos_ext_log("V96-MARKER interpose returned")
            }
        }
        .onChange(of: logSink) { _ in
            tvos_log_set_sink(logSink)
        }
    }

    // ─────────── Шапка ───────────

    @ViewBuilder
    private var headerBar: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 3) {
                Text("tvOS Root")
                    .font(.title2.weight(.bold))
                Text("AppleTV14,1 · J255AP / T8110 · tvOS 27.3 beta 24K5286g")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(buildMarker)
                    .font(.caption2)
                    .foregroundColor(.secondary.opacity(0.7))
            }
            Spacer()
            statusCluster
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 14)
    }

    private var buildMarker: String { "UI v9.01 +V34 MGSetAnswer override" }

    @ViewBuilder
    private var statusCluster: some View {
        if case let .running(name, started) = app.phase {
            Chip(text: "ВЫПОЛНЯЕТСЯ", color: .orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.footnote.weight(.semibold))
                TimelineView(.periodic(from: started, by: 1)) { ctx in
                    Text(fmtElapsed(Int(ctx.date.timeIntervalSince(started))))
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.orange)
                }
            }
        } else {
            if case .idle = app.phase {
                Chip(text: "ОЖИДАНИЕ", color: .gray)
            }
            if case let .done(name) = app.phase {
                Chip(text: "ЗАВЕРШЕН", color: .green)
                Text(name)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Text("стрелки — навигация · OK — запуск")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }

    // ─────────── Левая колонка (List = единственный интерактив) ───────────

    private var sideMenu: some View {
        List {
            stopRow
            vectorsSection
            netSection
            logControlsSection
        }
        .listStyle(.plain)
    }

    @ViewBuilder
    private var stopRow: some View {
        if app.phase.isRunning {
            Button {
                app.requestStop()
            } label: {
                HStack {
                    Image(systemName: "stop.fill")
                    Text("Остановить прогон")
                        .fontWeight(.bold)
                    Spacer()
                }
                .foregroundColor(.red)
            }
            .listRowBackground(Color.red.opacity(0.10))
        }
    }

    private var vectorsSection: some View {
        Section(header: Text("Векторы рутирования")) {
            ForEach(Array(vectors.enumerated()), id: \.offset) { _, vec in
                Button {
                    app.start(vec.title, vec.run)
                } label: {
                    VectorRowLabel(
                        title: vec.title,
                        subtitle: vec.subtitle,
                        isRunning: app.phase.runningName == vec.title,
                        isEnabled: !app.phase.isRunning
                    )
                }
                .disabled(app.phase.isRunning)
            }
        }
    }

    private var netSection: some View {
        Section(header: Text("Сетевой лог (UDP)")) {
            TextField("IP приёмника на ПК (порт 5140)", text: $logSink)
            Text(hintNet)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }

    private var hintNet: String {
        "Например 192.168.1.50. Строки лога дублируются на ПК (tools/loglisten.py). Пусто — выключено."
    }

    private var logControlsSection: some View {
        Section(header: Text("Лог")) {
            Button {
                app.autoscroll.toggle()
            } label: {
                HStack {
                    Text("Автопрокрутка")
                    Spacer()
                    Chip(text: app.autoscroll ? "ВКЛ" : "ВЫКЛ",
                         color: app.autoscroll ? .cyan : .gray)
                }
            }
            Button {
                app.clearLogs()
            } label: {
                HStack {
                    Text("Очистить лог")
                    Spacer()
                    Text("(\(app.logs.count))")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
        }
    }

    // ─────────── Правая колонка (дисплей) ───────────

    private var logColumn: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Поток событий")
                .font(.subheadline.weight(.bold))
                .foregroundColor(.secondary)
            logScroller
        }
    }

    private var logScroller: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical) {
                LazyVStack(alignment: .leading, spacing: 3) {
                    if app.logs.isEmpty {
                        Text(emptyHint)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                    ForEach(app.logs) { entry in
                        Text(entry.text)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(logTint(entry.text))
                            .id(entry.id)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }
            .focusable(true)
            .background(RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.03)))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1))
            .onChange(of: app.logs.count) { _ in
                if app.autoscroll, let last = app.logs.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private var emptyHint: String {
        "логов пока нет — выбери вектор и нажми OK"
    }
}

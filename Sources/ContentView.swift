import SwiftUI

// MARK: - C bridge

@_silgen_name("run_vnode_trigger")
func run_vnode_trigger()

@_silgen_name("run_vnode_hot_trigger")
func run_vnode_hot_trigger()

@_silgen_name("run_vmo_trigger")
func run_vmo_trigger()

@_silgen_name("run_upl_trigger")
func run_upl_trigger()

@_silgen_name("run_phystokv_trigger")
func run_phystokv_trigger()

@_silgen_name("run_iokit_trigger")
func run_iokit_trigger()

@_silgen_name("tvos_request_stop")
func tvos_request_stop()

@_silgen_name("tvos_log_swift")
func tvos_log_swift(_ message: UnsafePointer<CChar>) {
    let s = String(cString: message)
    AppState.shared.appendLog(s)
}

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

    private let maxLogs = 1000

    func appendLog(_ text: String) {
        DispatchQueue.main.async {
            self.logs.append(LogEntry(text: text))
            if self.logs.count > self.maxLogs {
                self.logs.removeFirst(self.logs.count - self.maxLogs)
            }
        }
    }

    /// Runs a trigger on a background queue; UI stays responsive the whole time.
    func start(_ name: String, _ block: @escaping () -> Void) {
        guard !phase.isRunning else { return }
        phase = .running(name, Date())
        appendLog("[*] \(name) — старт (фон, UI не блокируется)")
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

// MARK: - Helpers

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
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundColor(color)
            .background(color.opacity(0.18))
            .cornerRadius(10)
    }
}

private struct VectorRow: View {
    let title: String
    let subtitle: String
    let isRunning: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if isRunning {
                    Chip(text: "ИДЁТ", color: .orange)
                } else if isEnabled {
                    Chip(text: "ГОТОВ", color: .gray)
                } else {
                    Chip(text: "ЗАНЯТ", color: .red.opacity(0.7))
                }
            }
            .padding(.vertical, 6)
            .opacity(isEnabled || isRunning ? 1.0 : 0.45)
        }
        .buttonStyle(.plain)
        .focusable(true)
        .disabled(!isEnabled && !isRunning)
    }
}

// MARK: - Main view

struct ContentView: View {
    @StateObject private var app = AppState.shared

    private let vectors: [(String, String, () -> Void)] = [
        ("V1b. HotLink × Suspend",
         "точечная механика fix-диффа: hot inode + 1024 hardlinks + clonefile-suspend (60 c)",
         run_vnode_hot_trigger),
        ("V1. Vnode link-lock UAF",
         "fan-out: 64 слота, holder×recycler гонка (CVE-2026-132409, 60 c)",
         run_vnode_trigger),
        ("V2. Vmo-snapshot UAF",
         "clonefile + ftruncate + stale-size mmap fault",
         run_vmo_trigger),
        ("V3. UPL retype",
         "vm_upl_sk_retype_back kalloc-конфузия",
         run_upl_trigger),
        ("V4. phystokv probe",
         "clonefile page proxy",
         run_phystokv_trigger),
        ("V5. IOKit sweep",
         "заглушка: IOKit-заголовки отсутствуют в tvOS SDK",
         run_iokit_trigger),
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Состояние") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("AppleTV14,1 (J255AP / T8110) · tvOS 27.3 beta 24K5286g\nDarwin 27.3.0, xnu-13432.60.57~13")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        HStack(spacing: 10) {
                            if case .idle = app.phase {
                                Chip(text: "ОЖИДАНИЕ", color: .gray)
                                Text("Выберите вектор; пульт работает всегда")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            if case let .running(name, started) = app.phase {
                                Chip(text: "ВЫПОЛНЯЕТСЯ", color: .orange)
                                Text(name).font(.subheadline.weight(.semibold))
                                TimelineView(.periodic(from: started, by: 1)) { ctx in
                                    Text(fmtElapsed(Int(ctx.date.timeIntervalSince(started))))
                                        .font(.caption.monospacedDigit())
                                        .foregroundColor(.orange)
                                }
                            }
                            if case let .done(name) = app.phase {
                                Chip(text: "ЗАВЕРШЕН", color: .green)
                                Text("последний: \(name)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }

                        if app.phase.isRunning {
                            Button {
                                app.requestStop()
                            } label: {
                                Label("Остановить прогон", systemImage: "stop.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                            .focusable(true)
                        }
                    }
                }

                Section("Векторы рутирования") {
                    ForEach(Array(vectors.enumerated()), id: \.offset) { _, vec in
                        VectorRow(
                            title: vec.0,
                            subtitle: vec.1,
                            isRunning: app.phase.runningName == vec.0,
                            isEnabled: !app.phase.isRunning
                        ) {
                            app.start(vec.0) { vec.2() }
                        }
                    }
                }

                Section(header:
                    HStack {
                        Text("Лог")
                        Text("(\(app.logs.count))")
                            .foregroundColor(.secondary)
                        Spacer()
                        Button {
                            app.clearLogs()
                        } label: {
                            Text("Очистить")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.cyan)
                        }
                        .buttonStyle(.plain)
                        .focusable(true)
                    }
                ) {
                    ForEach(app.logs) { entry in
                        Text(entry.text)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(logTint(entry.text))
                            .id(entry.id)
                    }
                }
            }
            .navigationTitle("tvOS Root")
        }
    }
}

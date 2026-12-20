import SwiftUI

// ============================================================
// tvOS Root — интерфейс под пульт, канонический tvOS-паттерн:
// ВСЕ интерактивные контролы живут внутри List (гарантированные
// фокус + активация OK + системный зум). Правая колонка — чистый
// дисплей лога (только скролл). Триггеры работают в фоне,
// UI никогда не блокируется.
// ============================================================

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

@_silgen_name("run_avd_trigger")
func run_avd_trigger()

@_silgen_name("tvos_request_stop")
func tvos_request_stop()

@_silgen_name("tvos_log_set_sink")
func tvos_log_set_sink(_ spec: UnsafePointer<CChar>)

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
    @Published var autoscroll: Bool = true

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

/// Row content for one vector (rendered inside a List row — activation is
/// handled by the tvOS List machinery, not by custom focus hacks).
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

// MARK: - Main view

struct ContentView: View {
    @StateObject private var app = AppState.shared
    @AppStorage("logSink") private var logSink: String = ""

    private struct Vec {
        let title: String
        let subtitle: String
        let run: () -> Void
    }

    private let vectors: [Vec] = [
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
            subtitle: "CVE-2026-145441: синтетический H.264 с враждебными slice-заголовками → VTDecompression (живая kernel-write дыра на бете)",
            run: run_avd_trigger),
    ]

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.06)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // ─────────── Шапка (только индикация) ───────────
                HStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("tvOS Root")
                            .font(.title2.weight(.bold))
                        Text("AppleTV14,1 · J255AP / T8110 · tvOS 27.3 beta 24K5286g")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text("UI v5 · +V6 AppleAVD")
                            .font(.caption2)
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                    Spacer()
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
                .padding(.horizontal, 8)
                .padding(.bottom, 14)

                // ─────────── Колонки ───────────
                HStack(alignment: .top, spacing: 22) {

                    // Левая колонка: ЕДИСТВЕННЫЙ источник интерактива — List
                    List {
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

                        Section(header: Text("Сетевой лог (UDP)")) {
                            TextField("IP приёмника на ПК (порт 5140)", text: $logSink)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            Text("Например 192.168.1.50. Каждая строка лога дублируется на ПК "
                               "(там запустить tools/loglisten.py). Пусто — выключено.")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }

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
                    .listStyle(.plain)
                    .frame(width: 470)
                    .focusSection()

                    // Правая колонка: только просмотр лога
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Поток событий")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.secondary)

                        ScrollViewReader { proxy in
                            ScrollView(.vertical) {
                                LazyVStack(alignment: .leading, spacing: 3) {
                                    if app.logs.isEmpty {
                                        Text("логов пока нет — выбери вектор и нажми OK")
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
                            .onChange(of: app.logs.count) {
                                if app.autoscroll, let last = app.logs.last {
                                    proxy.scrollTo(last.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .focusSection()
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 64)
            .padding(.top, 44)
            .padding(.bottom, 32)
        }
        .onAppear {
            tvos_log_set_sink(logSink)
        }
        .onChange(of: logSink) {
            tvos_log_set_sink(logSink)
        }
    }
}

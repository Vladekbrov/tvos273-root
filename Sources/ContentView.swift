import SwiftUI

// ============================================================
// tvOS Root — интерфейс под пульт (Siri Remote)
// Схема: шапка (статус/таймер/СТОП) слева — меню векторов,
// справа — панель лога с автоскроллом. Фокус-движок tvOS:
// стрелки листают, OK активирует, вправо/влево переключает
// колонки. Во время прогона UI полностью отзывчив (фоновая
// очередь), остальные векторы блокируются, доступен мягкий СТОП.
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

    /// Trigger runs on a background queue; the UI never blocks.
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

/// Small rounded status label.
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

/// One selectable vector row (left column). Focus-aware custom card.
private struct VectorCard: View {
    let title: String
    let subtitle: String
    let isRunning: Bool
    let isEnabled: Bool
    let isFocused: Bool
    let action: () -> Void

    private var cardFill: Color {
        if isRunning { return Color.orange.opacity(0.16) }
        return Color.white.opacity(isFocused ? 0.13 : 0.05)
    }
    private var cardStroke: Color {
        if isRunning { return .orange.opacity(0.9) }
        return .white.opacity(isFocused ? 0.85 : 0.16)
    }

    var body: some View {
        Button(action: action) {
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
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16).fill(cardFill))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(cardStroke, lineWidth: isFocused ? 2 : 1))
            .scaleEffect(isFocused ? 1.02 : 1.0)
            .shadow(color: isFocused ? .white.opacity(0.18) : .clear, radius: 10)
            .opacity(isEnabled || isRunning ? 1.0 : 0.4)
            .animation(.easeOut(duration: 0.12), value: isFocused)
        }
        .buttonStyle(.plain)
        .focusable(true)
        .disabled(!isEnabled)
    }
}

// MARK: - Focus identifiers

private enum Spot: Hashable {
    case vector(Int)
    case stop
    case autoscroll
    case clear
    case logBody
}

// MARK: - Main view

struct ContentView: View {
    @StateObject private var app = AppState.shared
    @FocusState private var spot: Spot?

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
    ]

    var body: some View {
        ZStack {
            // 10-foot UI фон
            Color(red: 0.04, green: 0.04, blue: 0.06)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // ─────────── Шапка ───────────
                HStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("tvOS Root")
                            .font(.title2.weight(.bold))
                        Text("AppleTV14,1 · J255AP / T8110 · tvOS 27.3 beta 24K5286g")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // Статус-кластер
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
                        Button {
                            app.requestStop()
                        } label: {
                            Label("Стоп", systemImage: "stop.fill")
                                .font(.subheadline.weight(.bold))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.red.opacity(0.85)))
                                .foregroundColor(.white)
                        }
                        .buttonStyle(.plain)
                        .focusable(true)
                        .focused($spot, equals: .stop)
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
                .padding(.bottom, 18)

                // ─────────── Колонки ───────────
                HStack(alignment: .top, spacing: 22) {

                    // Левая колонка: векторы
                    VStack(spacing: 12) {
                        ForEach(Array(vectors.enumerated()), id: \.offset) { idx, vec in
                            VectorCard(
                                title: vec.title,
                                subtitle: vec.subtitle,
                                isRunning: app.phase.runningName == vec.title,
                                isEnabled: !app.phase.isRunning,
                                isFocused: spot == .vector(idx),
                                action: { app.start(vec.title, vec.run) }
                            )
                            .focused($spot, equals: .vector(idx))
                        }
                    }
                    .frame(width: 430)
                    .focusSection()

                    // Правая колонка: лог
                    VStack(spacing: 10) {
                        HStack(spacing: 12) {
                            Text("Лог")
                                .font(.subheadline.weight(.bold))
                            Text("(\(app.logs.count))")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Spacer()

                            Button {
                                app.autoscroll.toggle()
                            } label: {
                                Chip(text: app.autoscroll ? "АВТО ВКЛ" : "АВТО ВЫКЛ",
                                     color: app.autoscroll ? .cyan : .gray)
                            }
                            .buttonStyle(.plain)
                            .focusable(true)
                            .focused($spot, equals: .autoscroll)

                            Button {
                                app.clearLogs()
                            } label: {
                                Chip(text: "ОЧИСТИТЬ", color: .purple)
                            }
                            .buttonStyle(.plain)
                            .focusable(true)
                            .focused($spot, equals: .clear)
                        }
                        .focusSection()

                        ScrollViewReader { proxy in
                            ScrollView(.vertical) {
                                LazyVStack(alignment: .leading, spacing: 3) {
                                    if app.logs.isEmpty {
                                        Text("логов пока нет — выбери вектор слева и нажми OK")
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
                            .focused($spot, equals: .logBody)
                            .background(RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.03)))
                            .overlay(RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color.white.opacity(spot == .logBody ? 0.5 : 0.1),
                                              lineWidth: spot == .logBody ? 2 : 1))
                            .onChange(of: app.logs.count) {
                                if app.autoscroll, let last = app.logs.last {
                                    withAnimation(nil) {
                                        proxy.scrollTo(last.id, anchor: .bottom)
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 64)
            .padding(.top, 48)
            .padding(.bottom, 36)
        }
    }
}

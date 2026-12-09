import SwiftUI

/// Полноэкранный режим чистого снега для демонстрации на другом экране.
/// Тап по экрану скрывает/показывает элементы управления.
struct DisplayView: View {
    @Environment(SnowSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    @State private var engine = SnowEngine()
    @State private var controlsVisible = true
    @State private var background: Background = .night

    enum Background: String, CaseIterable, Identifiable {
        case night = "Ночь", black = "Чёрный", dusk = "Сумерки"
        var id: String { rawValue }

        var gradient: LinearGradient {
            switch self {
            case .night:
                LinearGradient(colors: [Color(red: 0.03, green: 0.06, blue: 0.2),
                                        Color(red: 0.2, green: 0.32, blue: 0.55)],
                               startPoint: .top, endPoint: .bottom)
            case .black:
                LinearGradient(colors: [.black, .black], startPoint: .top, endPoint: .bottom)
            case .dusk:
                LinearGradient(colors: [Color(red: 0.15, green: 0.1, blue: 0.3),
                                        Color(red: 0.7, green: 0.4, blue: 0.5)],
                               startPoint: .top, endPoint: .bottom)
            }
        }
    }

    var body: some View {
        ZStack {
            background.gradient.ignoresSafeArea()

            SnowCanvas(engine: engine, params: settings.params, palette: .white)
                .ignoresSafeArea()

            if controlsVisible {
                controls.transition(.opacity)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.3)) { controlsVisible.toggle() }
        }
        .statusBarHidden(!controlsVisible)
        .persistentSystemOverlays(controlsVisible ? .automatic : .hidden)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var controls: some View {
        VStack {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .padding(12)
                        .background(.ultraThinMaterial, in: Circle())
                }
                Spacer()
                if settings.mode.accumulates {
                    Button { engine.clearPile() } label: {
                        Label("Очистить", systemImage: "trash")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 14).padding(.vertical, 10)
                            .background(.ultraThinMaterial, in: Capsule())
                    }
                }
            }
            .padding(.horizontal)
            .foregroundStyle(.white)

            Spacer()

            VStack(spacing: 12) {
                Picker("Фон", selection: $background) {
                    ForEach(Background.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                Text("Нажмите на экран, чтобы скрыть или показать элементы")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
        .preferredColorScheme(.dark)
    }
}

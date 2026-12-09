import SwiftUI

struct ContentView: View {
    @Environment(SnowSettings.self) private var settings
    @State private var showDisplay = false

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            GeometryReader { geo in
                VStack(spacing: 0) {
                    SnowPreviewPanel()
                        .frame(height: geo.size.height * 0.33)

                    List {
                        Section {
                            Toggle(isOn: $settings.isEnabled.animation()) {
                                SettingsRowLabel(title: "Снег", icon: "snowflake", color: .blue)
                            }
                        } footer: {
                            Text("Снег отображается поверх всех экранов приложения и не блокирует нажатия.")
                        }

                        Section {
                            NavigationLink {
                                EffectsView()
                            } label: {
                                SettingsRowLabel(title: "Эффекты", icon: "sparkles",
                                                 color: .purple, detail: settings.mode.title)
                            }

                            Button {
                                showDisplay = true
                            } label: {
                                HStack {
                                    SettingsRowLabel(title: "Показ на экране",
                                                     icon: "rectangle.on.rectangle", color: .orange)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                SettingsView()
                            } label: {
                                SettingsRowLabel(title: "Настройки", icon: "gearshape.fill", color: .gray)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(isPresented: $showDisplay) {
            DisplayView().environment(settings)
        }
        .snowOverlay()   // глобальный слой снега поверх всех экранов
    }
}

/// Верхняя панель: живой превью и индикатор состояния снега.
struct SnowPreviewPanel: View {
    @Environment(SnowSettings.self) private var settings
    @State private var engine = SnowEngine()

    var body: some View {
        ZStack {
            if settings.isEnabled {
                SnowCanvas(engine: engine, params: settings.params, palette: .white)
                    .ignoresSafeArea(edges: .top)
                    .transition(.opacity)
            }

            VStack(spacing: 6) {
                Spacer()
                Label(settings.isEnabled ? "Снег включён" : "Снег выключен",
                      systemImage: settings.isEnabled ? "snowflake" : "moon.zzz.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.ultraThinMaterial.opacity(0.7), in: Capsule())
                    .padding(.bottom, 12)
            }
        }
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            LinearGradient(
                colors: settings.isEnabled
                    ? [Color(red: 0.05, green: 0.09, blue: 0.25), Color(red: 0.25, green: 0.38, blue: 0.62)]
                    : [Color(white: 0.12), Color(white: 0.25)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
        }
        .clipped()
        .animation(.easeInOut(duration: 0.5), value: settings.isEnabled)
    }
}

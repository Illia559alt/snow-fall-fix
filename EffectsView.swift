import SwiftUI

struct EffectsView: View {
    @Environment(SnowSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings

        List {
            Section("Режим снега") {
                ForEach(SnowMode.allCases) { mode in
                    Button {
                        withAnimation { settings.mode = mode }
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIcon(systemName: mode.icon, color: mode.color)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(mode.title).foregroundStyle(.primary)
                                Text(mode.subtitle).font(.footnote).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if settings.mode == mode {
                                Image(systemName: "checkmark").foregroundStyle(.blue)
                                    .fontWeight(.semibold)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }

            if settings.mode == .accumulation {
                Section {
                    Button(role: .destructive) {
                        settings.overlayEngine.clearPile()
                    } label: {
                        Label("Очистить сугробы", systemImage: "trash")
                    }
                } footer: {
                    Text("Снег оседает у нижнего края экрана. Сугробы тают при очистке или смене режима. Включите «Снег» на главном экране, чтобы они копились.")
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Эффекты")
        .navigationBarTitleDisplayMode(.inline)
    }
}

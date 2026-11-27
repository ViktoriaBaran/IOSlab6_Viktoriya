
import SwiftUI

struct SettingsView: View {

    @ObservedObject var settings: AppSettings

    var body: some View {
        Form {

            Section("Оформлення") {

                // Перемикач теми
                Toggle(
                    "Темна тема",
                    isOn: $settings.isDarkMode
                )

                // Налаштування розміру тексту
                VStack(alignment: .leading, spacing: 12) {

                    HStack {
                        Text("Розмір тексту")

                        Spacer()

                        Text("\(Int(settings.fontSize))")
                            .foregroundColor(.secondary)
                    }

                    Slider(
                        value: $settings.fontSize,
                        in: 14...26,
                        step: 2
                    )
                    .tint(.cyan)

                    Text("Приклад тексту погоди")
                        .font(.system(size: settings.fontSize))
                }
            }

            Section("Збереження") {
                Label(
                    "Налаштування зберігаються автоматично",
                    systemImage: "checkmark.circle.fill"
                )
                .font(.footnote)
                .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Налаштування")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(
            settings.isDarkMode ? .dark : .light
        )
    }
}

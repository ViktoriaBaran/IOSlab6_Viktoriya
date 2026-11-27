
import SwiftUI
import Combine

// Клас для керування налаштуваннями
class AppSettings: ObservableObject {

    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(
                isDarkMode,
                forKey: "isDarkMode"
            )
        }
    }

    @Published var fontSize: Double {
        didSet {
            UserDefaults.standard.set(
                fontSize,
                forKey: "fontSize"
            )
        }
    }

    init() {
        isDarkMode = UserDefaults.standard.object(
            forKey: "isDarkMode"
        ) as? Bool ?? true

        fontSize = UserDefaults.standard.object(
            forKey: "fontSize"
        ) as? Double ?? 18
    }
}


import Foundation

// Клас для роботи з локальним файлом погоди
class WeatherStorage {

    // Шлях до файлу weather.json
    private var fileURL: URL {
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        return documents.appendingPathComponent(
            "weather.json"
        )
    }

    // Збереження погоди у JSON-файл
    func saveWeather(_ weather: WeatherResponse) {
        do {
            let data = try JSONEncoder().encode(weather)

            try data.write(
                to: fileURL,
                options: .atomic
            )

            print("Погоду успішно збережено")
            print("АКТУАЛЬНИЙ ШЛЯХ: \(fileURL.path)")
        } catch {
            print("Помилка збереження: \(error)")
        }
    }

    // Завантаження погоди з JSON-файлу
    func loadWeather() -> WeatherResponse? {

        // Перевіряємо існування файлу
        guard FileManager.default.fileExists(
            atPath: fileURL.path
        ) else {
            print("Збереженого файлу ще немає")
            return nil
        }

        do {
            let data = try Data(contentsOf: fileURL)

            let weather = try JSONDecoder().decode(
                WeatherResponse.self,
                from: data
            )

            print("Погоду завантажено з файлу")
            return weather

        } catch {
            print("Помилка читання: \(error)")
            return nil
        }
    }
}

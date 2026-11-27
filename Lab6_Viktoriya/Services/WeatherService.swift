
import Foundation

// Сервіс отримання погоди через OpenWeatherMap API
class WeatherService {

    private let apiKey = Bundle.main.object(
        forInfoDictionaryKey: "OPENWEATHER_API_KEY"
    ) as? String ?? ""

    // Отримання погоди за назвою міста
    func fetchWeather(
        for city: String,
        completion: @escaping (WeatherResponse?) -> Void
    ) {
        // Кодування назви міста для URL
        var components = URLComponents(
            string: "https://api.openweathermap.org/data/2.5/weather"
        )

        components?.queryItems = [
            URLQueryItem(name: "q", value: city),
            URLQueryItem(name: "units", value: "metric"),
            URLQueryItem(name: "lang", value: "ua"),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else {
            DispatchQueue.main.async {
                completion(nil)
            }
            return
        }

        // Асинхронний HTTP-запит
        URLSession.shared.dataTask(with: url) {
            data, response, error in

            if let error = error {
                print("Помилка мережі: \(error.localizedDescription)")

                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            // Перевірка статусу HTTP
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200,
                  let data = data else {

                print("Не вдалося отримати погоду")

                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            do {
                // Перетворення JSON на модель Swift
                let weather = try JSONDecoder().decode(
                    WeatherResponse.self,
                    from: data
                )

                DispatchQueue.main.async {
                    completion(weather)
                }
            } catch {
                print("Помилка JSON: \(error)")

                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
        .resume()
    }
}

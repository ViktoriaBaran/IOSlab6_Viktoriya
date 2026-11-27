
import Foundation
import Combine

class WeatherViewModel: ObservableObject {

    @Published var cityName: String = "Lviv" {
        didSet {
            debounceSearch()
        }
    }

    @Published var displayedCity: String = "Lviv"
    @Published var temperature: String = "--"
    @Published var description: String = "Введіть місто"
    @Published var humidity: String = "--"
    @Published var weatherIcon: String = "cloud.sun.fill"

    @Published var isLoading = false
    @Published var isSavedWeather = false
    @Published var hasWeather = false
    @Published var errorMessage: String?

    private let weatherService = WeatherService()
    private let weatherStorage = WeatherStorage()

    private var searchWorkItem: DispatchWorkItem?
    private var requestNumber = 0

    // Завантаження локальних даних при запуску
    init() {
        if let savedWeather = weatherStorage.loadWeather() {
            displayedCity = savedWeather.name
            cityName = savedWeather.name

            updateWeather(savedWeather)
            isSavedWeather = true
        }

        getWeather()
    }

    // Отримання погоди через API
    func getWeather() {
        let city = cityName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !city.isEmpty else { return }

        requestNumber += 1
        let currentRequest = requestNumber

        displayedCity = city
        isLoading = true
        errorMessage = nil

        weatherService.fetchWeather(for: city) {
            [weak self] response in

            guard let self = self else { return }

            // Перевірка актуальності запиту
            guard currentRequest == self.requestNumber,
                  self.cityName.trimmingCharacters(
                    in: .whitespacesAndNewlines
                  ) == city else {
                return
            }

            self.isLoading = false

            if let weather = response {

                // Успішне отримання погоди
                self.updateWeather(weather)
                self.isSavedWeather = false

                // Збереження у файл
                self.weatherStorage.saveWeather(weather)

            } else {

                // Помилка пошуку або мережі
                self.hasWeather = false
                self.isSavedWeather = false
                self.temperature = "--"
                self.humidity = "--"
                self.description = "Погода недоступна"
                self.weatherIcon = "cloud.slash.fill"

                self.errorMessage =
                    "Не вдалося знайти місто або отримати погоду. Перевірте назву та інтернет-з'єднання."
            }
        }
    }

    // Оновлення погодних даних
    private func updateWeather(_ weather: WeatherResponse) {
        displayedCity = weather.name

        temperature = "\(Int(weather.main.temp.rounded()))°C"

        description = weather.weather.first?
            .description.capitalized ?? "Немає опису"

        humidity = "\(weather.main.humidity)%"

        let icon = weather.weather.first?.icon ?? "01d"

        switch icon.prefix(2) {
        case "01":
            weatherIcon = "sun.max.fill"
        case "02":
            weatherIcon = "cloud.sun.fill"
        case "03", "04":
            weatherIcon = "cloud.fill"
        case "09", "10":
            weatherIcon = "cloud.rain.fill"
        case "11":
            weatherIcon = "cloud.bolt.rain.fill"
        case "13":
            weatherIcon = "cloud.snow.fill"
        case "50":
            weatherIcon = "cloud.fog.fill"
        default:
            weatherIcon = "cloud.sun.fill"
        }

        hasWeather = true
        errorMessage = nil
    }

    // Автоматичний пошук після введення
    private func debounceSearch() {
        searchWorkItem?.cancel()
        requestNumber += 1

        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }

            let city = self.cityName.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            guard !city.isEmpty else { return }

            self.getWeather()
        }

        searchWorkItem = workItem

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.8,
            execute: workItem
        )
    }
}

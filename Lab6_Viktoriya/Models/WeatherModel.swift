
import Foundation

// Основна модель відповіді OpenWeatherMap API
struct WeatherResponse: Codable {
    let name: String
    let main: MainWeather
    let weather: [WeatherDescription]
}

// Температура та вологість
struct MainWeather: Codable {
    let temp: Double
    let humidity: Int
}

// Опис погоди та код іконки
struct WeatherDescription: Codable {
    let description: String
    let icon: String
}

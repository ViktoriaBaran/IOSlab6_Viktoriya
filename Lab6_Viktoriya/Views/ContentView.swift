
import SwiftUI

struct ContentView: View {

    @StateObject private var viewModel = WeatherViewModel()
    @StateObject private var settings = AppSettings()

    private var textColor: Color {
        settings.isDarkMode ? .white : .black
    }

    var body: some View {
        NavigationStack {
            ZStack {

                LinearGradient(
                    colors: settings.isDarkMode
                        ? [
                            Color.blue.opacity(0.65),
                            Color.black.opacity(0.9)
                        ]
                        : [
                            Color.cyan.opacity(0.4),
                            Color.white
                        ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 25) {

                    // Пошук міста
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.cyan)

                        TextField(
                            "Введіть місто...",
                            text: $viewModel.cityName
                        )
                        .foregroundColor(textColor)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                        .submitLabel(.search)
                        .onSubmit {
                            viewModel.getWeather()
                        }
                    }
                    .padding()
                    .background(
                        settings.isDarkMode
                            ? Color.white.opacity(0.15)
                            : Color.white.opacity(0.7)
                    )
                    .cornerRadius(12)
                    .padding(.horizontal)

                    // Картка погоди
                    VStack(spacing: 18) {

                        if viewModel.isLoading {

                            ProgressView("Завантаження погоди...")
                                .tint(.cyan)
                                .foregroundColor(textColor)
                                .padding(30)

                        } else if let error = viewModel.errorMessage {

                            // Екран помилки
                            Image(systemName: "cloud.slash.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 85, height: 85)
                                .foregroundColor(.orange)

                            Text(viewModel.displayedCity)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(textColor)

                            Text("Погода недоступна")
                                .font(.headline)
                                .foregroundColor(.red)

                            Text(error)
                                .font(.system(size: settings.fontSize))
                                .foregroundColor(textColor.opacity(0.8))
                                .multilineTextAlignment(.center)

                        } else if viewModel.hasWeather {

                            // Успішно отримана погода
                            Image(systemName: viewModel.weatherIcon)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .foregroundColor(.cyan)

                            Text(viewModel.displayedCity)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(textColor)

                            Text(viewModel.temperature)
                                .font(.system(
                                    size: 60,
                                    weight: .bold,
                                    design: .rounded
                                ))
                                .foregroundColor(textColor)

                            Text(viewModel.description)
                                .font(.system(size: settings.fontSize))
                                .foregroundColor(textColor.opacity(0.8))
                                .multilineTextAlignment(.center)

                            Text("Вологість: \(viewModel.humidity)")
                                .font(.system(size: settings.fontSize))
                                .foregroundColor(textColor.opacity(0.8))

                            if viewModel.isSavedWeather {
                                Label(
                                    "Збережені дані",
                                    systemImage: "internaldrive"
                                )
                                .font(.caption)
                                .foregroundColor(.orange)
                            }

                        } else {
                            Text("Введіть назву міста")
                                .foregroundColor(textColor)
                        }
                    }
                    .padding(25)
                    .frame(maxWidth: .infinity)
                    .background(
                        settings.isDarkMode
                            ? Color.white.opacity(0.1)
                            : Color.white.opacity(0.7)
                    )
                    .cornerRadius(20)
                    .padding(.horizontal)

                    Spacer()
                }
                .padding(.top, 15)
            }
            .navigationTitle("Погода")
            .toolbar {

                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        viewModel.getWeather()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView(settings: settings)
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
        }
        .preferredColorScheme(
            settings.isDarkMode ? .dark : .light
        )
    }
}

#Preview {
    ContentView()
}

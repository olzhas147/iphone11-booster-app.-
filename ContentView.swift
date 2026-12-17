import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var monitor: DeviceMonitor

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Главная", systemImage: "square.grid.2x2.fill") }

            PerformanceView()
                .tabItem { Label("Система", systemImage: "gauge.with.dots.needle.67percent") }

            BatteryView()
                .tabItem { Label("Батарея", systemImage: "battery.100percent") }

            StorageView()
                .tabItem { Label("Память", systemImage: "internaldrive") }

            GamingView()
                .tabItem { Label("Игры", systemImage: "gamecontroller.fill") }
        }
        .tint(BoosterStyle.accent)
        .onAppear { monitor.refresh() }
    }
}

enum BoosterStyle {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.095, blue: 0.14)
    static let accent = Color(red: 0.12, green: 0.78, blue: 1.0)
    static let purple = Color(red: 0.55, green: 0.35, blue: 1.0)
    static let muted = Color.white.opacity(0.58)
}

struct ScreenShell<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    content
                }
                .padding(18)
            }
            .background(BoosterStyle.background.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct Panel<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(BoosterStyle.panel, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.06), lineWidth: 1))
    }
}

struct MetricTile: View {
    let title: String
    let value: String
    let detail: String
    let icon: String
    var tint: Color = BoosterStyle.accent

    var body: some View {
        Panel {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
            Text(detail)
                .font(.caption)
                .foregroundStyle(BoosterStyle.muted)
        }
    }
}

struct DashboardView: View {
    @EnvironmentObject private var monitor: DeviceMonitor

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScreenShell(title: "Booster") {
            VStack(alignment: .leading, spacing: 5) {
                Text("IPHONE 11 • A13 BIONIC")
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(BoosterStyle.accent)
                Text("Центр управления")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text("Проверяй состояние и получай рекомендации.")
                    .font(.subheadline)
                    .foregroundStyle(BoosterStyle.muted)
            }

            Panel {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("СОСТОЯНИЕ УСТРОЙСТВА")
                            .font(.caption.weight(.bold))
                            .tracking(1)
                            .foregroundStyle(BoosterStyle.muted)
                        Text("Мониторинг активен")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                        Text("Это диагностическая панель, а не разгон процессора.")
                            .font(.caption)
                            .foregroundStyle(BoosterStyle.muted)
                    }
                    Spacer()
                    Image(systemName: "bolt.shield.fill")
                        .font(.system(size: 38))
                        .foregroundStyle(BoosterStyle.accent)
                }
            }

            LazyVGrid(columns: columns, spacing: 12) {
                MetricTile(title: "Батарея", value: "\(monitor.batteryLevel)%", detail: monitor.batteryState, icon: "battery.100percent")
                MetricTile(title: "Свободно", value: String(format: "%.1f GB", monitor.storageFreeGB), detail: "Хранилище", icon: "internaldrive")
                MetricTile(title: "Терморежим", value: monitor.thermalState, detail: "Системная оценка", icon: "thermometer.medium", tint: BoosterStyle.purple)
                MetricTile(title: "Модель", value: "iPhone 11", detail: "A13 Bionic", icon: "iphone")
            }

            Button {
                monitor.refresh()
            } label: {
                Label("Обновить показатели", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(BoosterStyle.accent, in: RoundedRectangle(cornerRadius: 15))
                    .foregroundStyle(.black)
            }

            Text("Обновлено: \(monitor.lastUpdated.formatted(date: .omitted, time: .shortened))")
                .font(.caption2)
                .foregroundStyle(BoosterStyle.muted)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

struct PerformanceView: View {
    @EnvironmentObject private var monitor: DeviceMonitor

    var body: some View {
        ScreenShell(title: "Система") {
            Panel {
                Label("Диагностика", systemImage: "waveform.path.ecg")
                    .font(.headline)
                    .foregroundStyle(BoosterStyle.accent)
                Text("Текущий терморежим: \(monitor.thermalState)")
                    .font(.title3.bold())
                Text("iOS сообщает приложению общий тепловой статус устройства. Прямое измерение температуры процессора сторонним приложением недоступно.")
                    .font(.subheadline)
                    .foregroundStyle(BoosterStyle.muted)
            }
            Panel {
                Text("Полезные действия")
                    .font(.headline)
                TipRow(icon: "arrow.clockwise", title: "Перезапусти iPhone", detail: "Может помочь, если интерфейс временно зависает.")
                TipRow(icon: "square.stack.3d.up", title: "Закрой зависшее приложение", detail: "Не нужно постоянно закрывать все приложения вручную.")
                TipRow(icon: "gearshape", title: "Проверь обновления iOS", detail: "Устанавливай обновления после проверки свободного места и совместимости.")
            }
        }
    }
}

struct BatteryView: View {
    @EnvironmentObject private var monitor: DeviceMonitor

    var body: some View {
        ScreenShell(title: "Батарея") {
            Panel {
                HStack(alignment: .center) {
                    Image(systemName: "battery.100percent")
                        .font(.system(size: 42))
                        .foregroundStyle(BoosterStyle.accent)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(monitor.batteryLevel)%")
                            .font(.largeTitle.bold())
                        Text(monitor.batteryState)
                            .foregroundStyle(BoosterStyle.muted)
                    }
                }
                Text("Приложение показывает уровень заряда. Максимальную ёмкость аккумулятора смотри в Настройки → Аккумулятор → Состояние аккумулятора и зарядка.")
                    .font(.subheadline)
                    .foregroundStyle(BoosterStyle.muted)
            }
            Panel {
                Text("Советы")
                    .font(.headline)
                TipRow(icon: "sun.max", title: "Уменьши яркость", detail: "Экран часто заметно влияет на расход энергии.")
                TipRow(icon: "battery.25", title: "Включай режим энергосбережения", detail: "Особенно когда заряд низкий.")
                TipRow(icon: "thermometer.sun", title: "Избегай перегрева", detail: "Не оставляй телефон на солнце и не играй во время зарядки, если он сильно нагревается.")
            }
        }
    }
}

struct StorageView: View {
    @EnvironmentObject private var monitor: DeviceMonitor

    var body: some View {
        ScreenShell(title: "Хранилище") {
            Panel {
                Text("Использование памяти")
                    .font(.headline)
                Text(String(format: "%.1f GB занято", monitor.storageUsedGB))
                    .font(.title2.bold())
                ProgressView(value: monitor.storageUsagePercent)
                    .tint(BoosterStyle.accent)
                Text(String(format: "%.1f GB свободно из %.1f GB", monitor.storageFreeGB, monitor.storageTotalGB))
                    .font(.subheadline)
                    .foregroundStyle(BoosterStyle.muted)
                Text("Показатель может отличаться от раздела «Хранилище iPhone» в настройках, поскольку iOS учитывает системные данные отдельно.")
                    .font(.caption)
                    .foregroundStyle(BoosterStyle.muted)
            }
            Panel {
                TipRow(icon: "photo", title: "Проверь большие видео", detail: "Удаляй только те файлы, которые больше не нужны.")
                TipRow(icon: "message", title: "Проверь вложения", detail: "Большие файлы в переписках могут занимать место.")
                TipRow(icon: "gearshape", title: "Открой настройки хранилища", detail: "Настройки → Основные → Хранилище iPhone.")
            }
        }
    }
}

struct GamingView: View {
    var body: some View {
        ScreenShell(title: "Gaming Mode") {
            Panel {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(BoosterStyle.accent)
                Text("Подготовка к игре")
                    .font(.title2.bold())
                Text("iOS не позволяет стороннему приложению принудительно повышать FPS, разгонять A13 или управлять памятью других приложений. Но можно подготовить устройство к более стабильной игре.")
                    .font(.subheadline)
                    .foregroundStyle(BoosterStyle.muted)
            }
            Panel {
                TipRow(icon: "battery.100percent", title: "Заряди устройство", detail: "Не начинай долгую игровую сессию с критически низким зарядом.")
                TipRow(icon: "thermometer.medium", title: "Следи за нагревом", detail: "Если iPhone становится горячим, сделай перерыв.")
                TipRow(icon: "moon", title: "Включи фокусирование", detail: "Сократи количество отвлекающих уведомлений.")
                TipRow(icon: "slider.horizontal.3", title: "Настрой графику в игре", detail: "Для стабильности попробуй снизить графические эффекты и разрешённую частоту кадров.")
            }
        }
    }
}

struct TipRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(BoosterStyle.accent)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail).font(.caption).foregroundStyle(BoosterStyle.muted)
            }
        }
    }
}

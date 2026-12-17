import Foundation
import UIKit
import Combine

@MainActor
final class DeviceMonitor: ObservableObject {
    @Published private(set) var batteryLevel: Int = 0
    @Published private(set) var batteryState: String = "Unknown"
    @Published private(set) var storageUsedGB: Double = 0
    @Published private(set) var storageTotalGB: Double = 0
    @Published private(set) var thermalState: String = "Unknown"
    @Published private(set) var lastUpdated: Date = .now

    init() {
        refresh()
    }

    func refresh() {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true

        if device.batteryLevel >= 0 {
            batteryLevel = Int((device.batteryLevel * 100).rounded())
        } else {
            batteryLevel = 0
        }

        switch device.batteryState {
        case .charging: batteryState = "Charging"
        case .full: batteryState = "Full"
        case .unplugged: batteryState = "Not charging"
        default: batteryState = "Unknown"
        }

        switch ProcessInfo.processInfo.thermalState {
        case .nominal: thermalState = "Normal"
        case .fair: thermalState = "Fair"
        case .serious: thermalState = "High"
        case .critical: thermalState = "Critical"
        @unknown default: thermalState = "Unknown"
        }

        do {
            let values = try URL(fileURLWithPath: NSHomeDirectory())
                .resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey])
            let total = Double(values.volumeTotalCapacity ?? 0)
            let available = Double(values.volumeAvailableCapacity ?? 0)
            storageTotalGB = total / 1_000_000_000
            storageUsedGB = max(0, (total - available) / 1_000_000_000)
        } catch {
            storageTotalGB = 0
            storageUsedGB = 0
        }

        lastUpdated = .now
    }

    var storageFreeGB: Double {
        max(0, storageTotalGB - storageUsedGB)
    }

    var storageUsagePercent: Double {
        guard storageTotalGB > 0 else { return 0 }
        return min(1, storageUsedGB / storageTotalGB)
    }
}

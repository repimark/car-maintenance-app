import Foundation
import Observation

enum AppTab: Hashable { case garage, log, add, analytics, reminders }

@Observable
final class Router {
    enum Screen { case garage, car, log, add, analytics, reminders, parts, fuel, addFuel }

    var screen: Screen = .garage
    var carId: String? = nil

    init() {
        // Dev hook: `simctl launch ... --screen car --car m3` to preview a specific screen.
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "--car"), i + 1 < args.count {
            carId = args[i + 1]
        }
        if let i = args.firstIndex(of: "--screen"), i + 1 < args.count {
            switch args[i + 1] {
            case "garage":    screen = .garage
            case "car":       screen = .car
            case "log":       screen = .log
            case "add":       screen = .add
            case "analytics": screen = .analytics
            case "reminders": screen = .reminders
            case "parts":     screen = .parts
            case "fuel":      screen = .fuel
            case "addFuel":   screen = .addFuel
            default: break
            }
        }
    }

    func openCar(_ id: String) { carId = id; screen = .car }
    func showLog()       { screen = .log }
    func showAdd()       { screen = .add }
    func showAnalytics() { screen = .analytics }
    func showReminders() { screen = .reminders }
    func showParts()     { screen = .parts }
    func showFuel()      { screen = .fuel }
    func showAddFuel()   { screen = .addFuel }

    func back() {
        let isSub: Bool = {
            switch screen {
            case .log, .add, .analytics, .reminders, .parts, .fuel, .addFuel: return true
            default: return false
            }
        }()
        if isSub, carId != nil {
            screen = .car
        } else {
            screen = .garage
            if screen == .garage { carId = nil }
        }
    }

    var currentTab: AppTab {
        switch screen {
        case .log:       return .log
        case .add:       return .add
        case .analytics: return .analytics
        case .reminders: return .reminders
        default:         return .garage
        }
    }

    func setTab(_ tab: AppTab) {
        switch tab {
        case .garage:    screen = .garage; carId = nil
        case .log:       screen = .log
        case .add:       screen = .add
        case .analytics: screen = .analytics
        case .reminders: screen = .reminders
        }
    }
}

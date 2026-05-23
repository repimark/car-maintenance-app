import Foundation

enum Urgency: String {
    case overdue, soon, planned, ok
}

struct NextService {
    let kind: String
    let dueIn: String
    let urgency: Urgency
}

struct Car: Identifiable, Hashable {
    let id: String
    let year: Int
    let make: String
    let model: String
    let nickname: String
    let plate: String
    let vin: String
    let mileage: Int
    let mileageUnit: String
    let purchased: String
    let nextService: NextService

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Car, rhs: Car) -> Bool { lhs.id == rhs.id }
}

struct NextDue {
    let mileage: Int?
    let date: String?
}

struct MaintenanceEntry: Identifiable {
    let id: String
    let carId: String
    let date: String
    let mileage: Int
    let service: String
    let category: String
    let parts: [String]
    let cost: Double
    let shop: String
    let notes: String
    let warranty: String
    let nextDue: NextDue
    let receipt: Bool
}

struct Reminder: Identifiable {
    let id: String
    let carId: String
    let kind: String
    let dueLabel: String
    let urgency: Urgency
    let est: Double
}

struct SpendCategory: Identifiable {
    var id: String { name }
    let name: String
    let amount: Double
    let colorHex: UInt32
}

struct SpendMonth: Identifiable {
    var id: String { m }
    let m: String
    let v: Double
}

struct Part: Identifiable {
    var id: String { "\(carId)-\(name)" }
    let carId: String
    let name: String
    let oem: String
    let installed: String
    let mileage: Int
    let life: String
    let remaining: Double
}

struct FuelFill: Identifiable {
    let id: String
    let carId: String
    let date: String
    let mileage: Int
    let gallons: Double
    let ppg: Double
    let station: String
    let grade: String
    let full: Bool
}

struct DecoratedFill: Identifiable {
    var id: String { fill.id }
    let fill: FuelFill
    let mpg: Double?
}

struct FuelStats {
    let fills: [DecoratedFill]
    let avgMpg: Double?
    let totalGals: Double
    let totalCost: Double
    let costPerMile: Double?
    let totalMiles: Int
}

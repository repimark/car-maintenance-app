import Foundation

enum SampleData {

    static let garage: [Car] = [
        Car(id: "m3", year: 2021, make: "BMW", model: "M3 Competition",
            nickname: "The Weekend", plate: "M3 · COMP", vin: "WBSPM9C57MFM12041",
            mileage: 24820, mileageUnit: "mi", purchased: "2022-03-18",
            nextService: NextService(kind: "Oil change", dueIn: "in 1,180 mi", urgency: .soon)),
        Car(id: "civic", year: 2018, make: "Honda", model: "Civic Type R",
            nickname: "Daily", plate: "CTR-018", vin: "SHHFK8G79JU200194",
            mileage: 78420, mileageUnit: "mi", purchased: "2019-08-04",
            nextService: NextService(kind: "Brake fluid", dueIn: "overdue 240 mi", urgency: .overdue)),
        Car(id: "q5", year: 2016, make: "Audi", model: "Q5 quattro",
            nickname: "Family", plate: "AUD-Q05", vin: "WA1L2AFP9GA050431",
            mileage: 124310, mileageUnit: "mi", purchased: "2020-11-22",
            nextService: NextService(kind: "Timing belt", dueIn: "in 6 months", urgency: .planned)),
    ]

    static let allEntries: [MaintenanceEntry] = [
        MaintenanceEntry(id: "e9", carId: "m3", date: "2026-04-12", mileage: 24210,
            service: "Track-day prep", category: "Inspection",
            parts: ["Brake pads — front (Pagid RSL29)", "Brake fluid (Motul RBF600)"],
            cost: 842.50, shop: "EAS Tuning, Anaheim",
            notes: "Bedded pads on the way home. Pedal feel improved noticeably. Pads ~85% remaining.",
            warranty: "12 months / 12,000 mi on labor",
            nextDue: NextDue(mileage: 34000, date: "2027-04-12"), receipt: true),
        MaintenanceEntry(id: "e8", carId: "m3", date: "2026-02-03", mileage: 22890,
            service: "Oil & filter", category: "Fluids",
            parts: ["Motul 8100 5W-30 (7 qt)", "Mahle OC1284 filter", "Crush washer"],
            cost: 184.20, shop: "DIY — home garage",
            notes: "Drained warm. No metal on magnetic plug. Reset SIA via OBD2.",
            warranty: "—",
            nextDue: NextDue(mileage: 32890, date: "2027-02-03"), receipt: false),
        MaintenanceEntry(id: "e7", carId: "civic", date: "2026-03-22", mileage: 77100,
            service: "Tire rotation + alignment", category: "Tires",
            parts: ["Alignment, 4-wheel"],
            cost: 165.00, shop: "Discount Tire, Pasadena",
            notes: "Pulled slightly left before. Tread depth: FL 6/32, FR 6/32, RL 7/32, RR 7/32.",
            warranty: "6 months on alignment",
            nextDue: NextDue(mileage: 82100, date: "2026-09-22"), receipt: true),
        MaintenanceEntry(id: "e6", carId: "civic", date: "2026-01-15", mileage: 74980,
            service: "Oil & filter", category: "Fluids",
            parts: ["Honda 0W-20 (4.5 qt)", "Honda OEM filter 15400-PLM-A02"],
            cost: 72.80, shop: "Honda of Pasadena",
            notes: "Free under service plan. Tech noted CV boot starting to weep, monitor.",
            warranty: "—",
            nextDue: NextDue(mileage: 82480, date: "2027-01-15"), receipt: true),
        MaintenanceEntry(id: "e5", carId: "q5", date: "2026-04-29", mileage: 124100,
            service: "Coolant flush", category: "Fluids",
            parts: ["G13 coolant (8L)", "Coolant reservoir cap"],
            cost: 318.00, shop: "Eurotek, Glendale",
            notes: "Old fluid was brownish. Pressure-tested system — held 15 psi for 20 min.",
            warranty: "24 months / 24,000 mi",
            nextDue: NextDue(mileage: 184100, date: "2030-04-29"), receipt: true),
        MaintenanceEntry(id: "e4", carId: "q5", date: "2025-11-08", mileage: 121580,
            service: "Spark plugs", category: "Engine",
            parts: ["NGK PFR7S8EG (×4)", "Coil pack boots (×4)"],
            cost: 412.40, shop: "Eurotek, Glendale",
            notes: "Old plugs gapped wide, gray dry deposits. Idle smoothed out after.",
            warranty: "12 months on parts",
            nextDue: NextDue(mileage: 181580, date: nil), receipt: true),
        MaintenanceEntry(id: "e3", carId: "m3", date: "2025-09-19", mileage: 19420,
            service: "Annual service", category: "Inspection",
            parts: ["Cabin filter", "Engine filter", "Wiper inserts"],
            cost: 612.00, shop: "BMW of Pasadena",
            notes: "Recall 23V-188 (fuel pump) checked — not affected.",
            warranty: "12 months / 12,000 mi",
            nextDue: NextDue(mileage: 29420, date: "2026-09-19"), receipt: true),
        MaintenanceEntry(id: "e2", carId: "civic", date: "2025-08-30", mileage: 71200,
            service: "Battery", category: "Electrical",
            parts: ["Honda OEM AGM 51R"],
            cost: 248.00, shop: "DIY — home garage",
            notes: "Old one tested at 380 CCA / 540 rated. Re-learned idle.",
            warranty: "36 months full replacement",
            nextDue: NextDue(mileage: nil, date: "2028-08-30"), receipt: false),
        MaintenanceEntry(id: "e1", carId: "q5", date: "2025-06-14", mileage: 118430,
            service: "Front brakes", category: "Brakes",
            parts: ["Pagid rotors (front pair)", "Textar pads", "Wear sensor"],
            cost: 884.00, shop: "Eurotek, Glendale",
            notes: "Rotors lipped, slight pulsation. Bedded over 200 mi.",
            warranty: "24 months / 24,000 mi",
            nextDue: NextDue(mileage: 158430, date: nil), receipt: true),
    ]

    static let allReminders: [Reminder] = [
        Reminder(id: "r1", carId: "civic", kind: "Brake fluid flush",         dueLabel: "overdue 240 mi", urgency: .overdue, est: 180),
        Reminder(id: "r2", carId: "m3",    kind: "Oil change",                dueLabel: "in 1,180 mi",    urgency: .soon,    est: 195),
        Reminder(id: "r3", carId: "m3",    kind: "Tire rotation",             dueLabel: "in 2,400 mi",    urgency: .soon,    est: 60),
        Reminder(id: "r4", carId: "q5",    kind: "Timing belt + water pump",  dueLabel: "in 6 months",    urgency: .planned, est: 2200),
        Reminder(id: "r5", carId: "civic", kind: "Transmission fluid",        dueLabel: "in 8,500 mi",    urgency: .planned, est: 220),
        Reminder(id: "r6", carId: "q5",    kind: "Annual inspection",         dueLabel: "in 11 months",   urgency: .planned, est: 320),
    ]

    static let spendByCategory: [SpendCategory] = [
        SpendCategory(name: "Fluids",     amount: 1318, colorHex: 0xFFB547),
        SpendCategory(name: "Brakes",     amount: 1726, colorHex: 0xFF6B35),
        SpendCategory(name: "Tires",      amount:  840, colorHex: 0x3AA8FF),
        SpendCategory(name: "Engine",     amount:  412, colorHex: 0x9B5CFF),
        SpendCategory(name: "Electrical", amount:  248, colorHex: 0x34D399),
        SpendCategory(name: "Inspection", amount: 1454, colorHex: 0x94A3B8),
    ]

    static let spendByMonth: [SpendMonth] = [
        SpendMonth(m: "Jun", v:  884),
        SpendMonth(m: "Jul", v:    0),
        SpendMonth(m: "Aug", v:  248),
        SpendMonth(m: "Sep", v:  612),
        SpendMonth(m: "Oct", v:    0),
        SpendMonth(m: "Nov", v:  412),
        SpendMonth(m: "Dec", v:    0),
        SpendMonth(m: "Jan", v:   72),
        SpendMonth(m: "Feb", v:  184),
        SpendMonth(m: "Mar", v:  165),
        SpendMonth(m: "Apr", v: 1160),
        SpendMonth(m: "May", v:    0),
    ]

    static let allParts: [Part] = [
        Part(carId: "m3",    name: "Brake pads — front", oem: "Pagid RSL29",          installed: "2026-04-12", mileage: 24210, life: "12,000 mi", remaining: 0.85),
        Part(carId: "m3",    name: "Brake fluid",        oem: "Motul RBF600",         installed: "2026-04-12", mileage: 24210, life: "24 months", remaining: 0.95),
        Part(carId: "m3",    name: "Engine oil",         oem: "Motul 8100 5W-30",     installed: "2026-02-03", mileage: 22890, life: "10,000 mi", remaining: 0.78),
        Part(carId: "m3",    name: "Cabin filter",       oem: "BMW 64119382886",      installed: "2025-09-19", mileage: 19420, life: "15,000 mi", remaining: 0.62),
        Part(carId: "civic", name: "Engine oil",         oem: "Honda 0W-20",          installed: "2026-01-15", mileage: 74980, life: "7,500 mi",  remaining: 0.55),
        Part(carId: "civic", name: "Battery",            oem: "Honda AGM 51R",        installed: "2025-08-30", mileage: 71200, life: "36 months", remaining: 0.72),
        Part(carId: "q5",    name: "Coolant",            oem: "VAG G13",              installed: "2026-04-29", mileage: 124100, life: "5 years",  remaining: 0.98),
        Part(carId: "q5",    name: "Spark plugs",        oem: "NGK PFR7S8EG",         installed: "2025-11-08", mileage: 121580, life: "60,000 mi", remaining: 0.95),
        Part(carId: "q5",    name: "Front rotors",       oem: "Pagid",                installed: "2025-06-14", mileage: 118430, life: "40,000 mi", remaining: 0.86),
    ]

    static let allFuelFills: [FuelFill] = [
        // M3
        FuelFill(id: "f1",  carId: "m3",    date: "2026-05-10", mileage: 24780, gallons: 15.42, ppg: 5.49, station: "Shell · Pasadena",  grade: "93", full: true),
        FuelFill(id: "f2",  carId: "m3",    date: "2026-04-28", mileage: 24470, gallons: 14.88, ppg: 5.42, station: "76 · Glendale",      grade: "93", full: true),
        FuelFill(id: "f3",  carId: "m3",    date: "2026-04-14", mileage: 24180, gallons: 15.10, ppg: 5.56, station: "Chevron · Burbank",  grade: "93", full: true),
        FuelFill(id: "f4",  carId: "m3",    date: "2026-04-02", mileage: 23890, gallons: 14.20, ppg: 5.49, station: "Shell · Pasadena",  grade: "93", full: true),
        FuelFill(id: "f5",  carId: "m3",    date: "2026-03-19", mileage: 23590, gallons:  8.40, ppg: 5.38, station: "Costco · Burbank",   grade: "93", full: false),
        FuelFill(id: "f6",  carId: "m3",    date: "2026-03-12", mileage: 23380, gallons: 15.62, ppg: 5.29, station: "Costco · Burbank",   grade: "93", full: true),
        // Civic
        FuelFill(id: "f7",  carId: "civic", date: "2026-05-14", mileage: 78360, gallons: 11.84, ppg: 4.65, station: "Costco · Burbank",   grade: "87", full: true),
        FuelFill(id: "f8",  carId: "civic", date: "2026-04-30", mileage: 78060, gallons: 11.20, ppg: 4.79, station: "Shell · Pasadena",  grade: "87", full: true),
        FuelFill(id: "f9",  carId: "civic", date: "2026-04-17", mileage: 77740, gallons: 11.45, ppg: 4.82, station: "Arco · Eagle Rock",  grade: "87", full: true),
        FuelFill(id: "f10", carId: "civic", date: "2026-04-03", mileage: 77420, gallons: 11.10, ppg: 4.65, station: "Costco · Burbank",   grade: "87", full: true),
        FuelFill(id: "f11", carId: "civic", date: "2026-03-18", mileage: 77110, gallons: 11.30, ppg: 4.71, station: "Shell · Pasadena",  grade: "87", full: true),
        // Q5
        FuelFill(id: "f12", carId: "q5",    date: "2026-05-08", mileage: 124220, gallons: 17.40, ppg: 5.39, station: "Chevron · Burbank", grade: "91", full: true),
        FuelFill(id: "f13", carId: "q5",    date: "2026-04-22", mileage: 123830, gallons: 16.95, ppg: 5.45, station: "76 · Glendale",      grade: "91", full: true),
        FuelFill(id: "f14", carId: "q5",    date: "2026-04-08", mileage: 123440, gallons: 16.70, ppg: 5.32, station: "Shell · Pasadena",  grade: "91", full: true),
        FuelFill(id: "f15", carId: "q5",    date: "2026-03-25", mileage: 123080, gallons: 16.30, ppg: 5.41, station: "Chevron · Burbank", grade: "91", full: true),
    ]

    // MARK: - lookups
    static func car(_ id: String) -> Car {
        garage.first { $0.id == id } ?? garage[0]
    }
    static func entries(for carId: String) -> [MaintenanceEntry] {
        allEntries.filter { $0.carId == carId }
    }
    static func parts(for carId: String) -> [Part] {
        allParts.filter { $0.carId == carId }
    }
    static func totalSpent(for carId: String) -> Double {
        entries(for: carId).reduce(0) { $0 + $1.cost }
    }
    static func entryCount(for carId: String) -> Int {
        entries(for: carId).count
    }
    static func fuel(for carId: String) -> [FuelFill] {
        allFuelFills.filter { $0.carId == carId }
    }

    // Same algorithm as shared-data.jsx::fuelStatsForCar
    static func fuelStats(for carId: String) -> FuelStats {
        let fills = fuel(for: carId)               // newest first
        let chrono = Array(fills.reversed())       // oldest first
        var lastFullChronoIdx: Int? = nil
        var pendingGals: Double = 0
        var decoratedChrono: [(FuelFill, Double?)] = []

        for f in chrono {
            var mpg: Double? = nil
            if let last = lastFullChronoIdx, f.full {
                let milesSince = Double(f.mileage - chrono[last].mileage)
                let galsUsed = pendingGals + f.gallons
                if milesSince > 0 && galsUsed > 0 {
                    mpg = milesSince / galsUsed
                }
            }
            decoratedChrono.append((f, mpg))
            if f.full {
                lastFullChronoIdx = decoratedChrono.count - 1
                pendingGals = 0
            } else {
                pendingGals += f.gallons
            }
        }

        let newestFirst = decoratedChrono.reversed().map { (fill, mpg) in
            DecoratedFill(fill: fill, mpg: mpg)
        }
        let mpgs = newestFirst.compactMap { $0.mpg }
        let avgMpg: Double? = mpgs.isEmpty ? nil : mpgs.reduce(0, +) / Double(mpgs.count)
        let totalGals = fills.reduce(0) { $0 + $1.gallons }
        let totalCost = fills.reduce(0) { $0 + $1.gallons * $1.ppg }
        let totalMiles = fills.isEmpty ? 0 : (fills.first!.mileage - fills.last!.mileage)
        let costPerMile: Double? = totalMiles > 0 ? totalCost / Double(totalMiles) : nil

        return FuelStats(fills: newestFirst, avgMpg: avgMpg, totalGals: totalGals,
                         totalCost: totalCost, costPerMile: costPerMile, totalMiles: totalMiles)
    }
}

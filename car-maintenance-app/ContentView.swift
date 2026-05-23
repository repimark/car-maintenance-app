import SwiftUI

struct ContentView: View {
    @State private var router = Router()

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            screenView
        }
        .scrollContentBackground(.hidden)
        .background(CarbonTheme.bg.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CarbonTabBar(tab: Binding(
                get: { router.currentTab },
                set: { router.setTab($0) }
            ))
        }
        .preferredColorScheme(.dark)
        .animation(.easeOut(duration: 0.18), value: router.screen)
    }

    @ViewBuilder
    private var screenView: some View {
        switch router.screen {
        case .garage:
            GarageView(router: router)
        case .car:
            if let id = router.carId {
                CarDetailView(carId: id, router: router)
            }
        case .log:
            MaintenanceLogView(carId: router.carId, router: router)
        case .add:
            AddEntryView(router: router)
        case .analytics:
            AnalyticsView(router: router)
        case .reminders:
            RemindersView(router: router)
        case .parts:
            if let id = router.carId {
                PartsView(carId: id, router: router)
            }
        case .fuel:
            if let id = router.carId {
                FuelLogView(carId: id, router: router)
            }
        case .addFuel:
            AddFuelView(carId: router.carId, router: router)
        }
    }
}

extension Router.Screen: Equatable {}

#Preview {
    ContentView()
}

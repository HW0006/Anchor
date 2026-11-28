import SwiftUI

@main
struct AnchorApp: App {
    @StateObject private var billStore = BillStore()
    @StateObject private var anchorStore = AnchorStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(billStore)
                .environmentObject(anchorStore)
        }
    }
}

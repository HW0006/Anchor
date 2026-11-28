import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            BillsView()
                .tabItem { Label("Bills", systemImage: "tortoise.fill") }

            MessagesView()
                .tabItem { Label("Say It", systemImage: "bird.fill") }

            FindWayView()
                .tabItem { Label("Find My Way", systemImage: "hare.fill") }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(BillStore())
        .environmentObject(AnchorStore())
}

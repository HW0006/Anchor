import SwiftUI
import CoreLocation
import MapKit

struct FindWayView: View {
    @EnvironmentObject var store: AnchorStore
    @StateObject private var locationManager = LocationManager()
    @State private var showingNameSheet = false
    @State private var newPointName = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    MascotHeader(symbolName: "hare.fill", tint: .orange, name: "Hopper the Hare", line: "Quick on my feet — I'll remember where you parked.")
                }
                Section {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundStyle(.blue)
                        if let location = locationManager.location {
                            Text("Current: \(location.coordinate.latitude, specifier: "%.4f"), \(location.coordinate.longitude, specifier: "%.4f")")
                                .font(.footnote)
                        } else {
                            Text("Finding your location…")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Button {
                        showingNameSheet = true
                    } label: {
                        Label("Drop an anchor here", systemImage: "mappin.and.ellipse")
                    }
                    .disabled(locationManager.location == nil)
                }

                Section("Saved places") {
                    if store.points.isEmpty {
                        ContentUnavailableView("No places saved", systemImage: "hare.fill", description: Text("Drop an anchor at your car, hotel, or home base so you can find your way back."))
                    } else {
                        ForEach(store.points) { point in
                            AnchorRow(point: point, from: locationManager.location)
                        }
                        .onDelete { offsets in
                            store.delete(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Find My Way")
            .onAppear { locationManager.requestLocation() }
            .refreshable { locationManager.requestLocation() }
            .alert("Name this place", isPresented: $showingNameSheet) {
                TextField("e.g. My car, Hotel", text: $newPointName)
                Button("Save") {
                    guard let location = locationManager.location else { return }
                    let name = newPointName.isEmpty ? "Saved place" : newPointName
                    store.add(AnchorPoint(name: name, latitude: location.coordinate.latitude, longitude: location.coordinate.longitude))
                    newPointName = ""
                }
                Button("Cancel", role: .cancel) {
                    newPointName = ""
                }
            }
        }
        .tint(.orange)
    }
}

struct AnchorRow: View {
    let point: AnchorPoint
    let from: CLLocation?

    var distanceText: String? {
        guard let from else { return nil }
        let pointLocation = CLLocation(latitude: point.latitude, longitude: point.longitude)
        let meters = from.distance(from: pointLocation)
        let measurement = Measurement(value: meters, unit: UnitLength.meters)
        return measurement.converted(to: .miles).value < 0.1
            ? "very close"
            : measurement.formatted(.measurement(width: .abbreviated, usage: .road))
    }

    var body: some View {
        Button {
            let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: point.coordinate))
            mapItem.name = point.name
            mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking])
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text(point.name)
                        .foregroundStyle(.primary)
                    Text("Saved \(point.savedAt.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let distanceText {
                    Text(distanceText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Image(systemName: "arrow.triangle.turn.up.right.diamond")
                    .foregroundStyle(.orange)
            }
        }
    }
}

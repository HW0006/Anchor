import Foundation
import CoreLocation

struct Bill: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var amount: Double
    var dueDate: Date
    var isPaid: Bool = false

    var daysUntilDue: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: dueDate)).day ?? 0
    }
}

final class BillStore: ObservableObject {
    @Published var bills: [Bill] = [] {
        didSet { save() }
    }

    private let key = "anchor.bills"

    init() {
        load()
    }

    func add(_ bill: Bill) {
        bills.append(bill)
    }

    func delete(at offsets: IndexSet) {
        bills.remove(atOffsets: offsets)
    }

    func togglePaid(_ bill: Bill) {
        guard let index = bills.firstIndex(where: { $0.id == bill.id }) else { return }
        bills[index].isPaid.toggle()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(bills) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Bill].self, from: data) else { return }
        bills = decoded
    }
}

struct MessageTemplate: Identifiable {
    let id = UUID()
    let title: String
    let text: String
}

let quickMessages: [MessageTemplate] = [
    MessageTemplate(title: "Running late", text: "Running late, sorry! I'll be there in about 15 minutes."),
    MessageTemplate(title: "Need a minute", text: "I need a few minutes to get myself together, please don't wait on me."),
    MessageTemplate(title: "Please call me", text: "Can you call me when you get a chance? I need some help right now."),
    MessageTemplate(title: "Overwhelmed", text: "I'm feeling overwhelmed right now, can we reschedule or talk later?"),
    MessageTemplate(title: "Where are you?", text: "I'm here and can't find you, where are you standing?"),
    MessageTemplate(title: "Lost, need help", text: "I'm a bit lost right now. Can you help me figure out where to go?")
]

struct AnchorPoint: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var latitude: Double
    var longitude: Double
    var savedAt: Date = Date()

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

final class AnchorStore: ObservableObject {
    @Published var points: [AnchorPoint] = [] {
        didSet { save() }
    }

    private let key = "anchor.points"

    init() {
        load()
    }

    func add(_ point: AnchorPoint) {
        points.append(point)
    }

    func delete(at offsets: IndexSet) {
        points.remove(atOffsets: offsets)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(points) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([AnchorPoint].self, from: data) else { return }
        points = decoded
    }
}

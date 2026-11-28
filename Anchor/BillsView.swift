import SwiftUI

struct BillsView: View {
    @EnvironmentObject var store: BillStore
    @State private var showingAdd = false

    var sortedBills: [Bill] {
        store.bills.sorted { $0.dueDate < $1.dueDate }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    MascotHeader(symbolName: "tortoise.fill", tint: .mint, name: "Penny the Tortoise", line: "Slow and steady — I'll keep track of what's due.")
                }
                if sortedBills.isEmpty {
                    ContentUnavailableView("No bills yet", systemImage: "tortoise.fill", description: Text("Add one so it's never a surprise."))
                } else {
                    ForEach(sortedBills) { bill in
                        BillRow(bill: bill)
                            .contentShape(Rectangle())
                            .onTapGesture { store.togglePaid(bill) }
                    }
                    .onDelete { offsets in
                        let idsToDelete = offsets.map { sortedBills[$0].id }
                        store.bills.removeAll { idsToDelete.contains($0.id) }
                    }
                }
            }
            .navigationTitle("Bills")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingAdd = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddBillSheet(store: store)
            }
        }
        .tint(.mint)
    }
}

struct BillRow: View {
    let bill: Bill

    var urgencyColor: Color {
        if bill.isPaid { return .secondary }
        if bill.daysUntilDue < 0 { return .red }
        if bill.daysUntilDue <= 3 { return .orange }
        return .primary
    }

    var dueText: String {
        if bill.isPaid { return "Paid" }
        if bill.daysUntilDue < 0 { return "\(-bill.daysUntilDue)d overdue" }
        if bill.daysUntilDue == 0 { return "Due today" }
        return "Due in \(bill.daysUntilDue)d"
    }

    var body: some View {
        HStack {
            Image(systemName: bill.isPaid ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(bill.isPaid ? .green : .secondary)
            VStack(alignment: .leading) {
                Text(bill.name)
                    .strikethrough(bill.isPaid)
                Text(bill.dueDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(bill.amount, format: .currency(code: "USD"))
                Text(dueText)
                    .font(.caption)
                    .foregroundStyle(urgencyColor)
            }
        }
    }
}

struct AddBillSheet: View {
    @ObservedObject var store: BillStore
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var amountText = ""
    @State private var dueDate = Date()

    var body: some View {
        NavigationStack {
            Form {
                TextField("Bill name", text: $name)
                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)
                DatePicker("Due date", selection: $dueDate, displayedComponents: .date)
            }
            .navigationTitle("New Bill")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let amount = Double(amountText) ?? 0
                        store.add(Bill(name: name.isEmpty ? "Bill" : name, amount: amount, dueDate: dueDate))
                        dismiss()
                    }
                }
            }
        }
    }
}

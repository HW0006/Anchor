import SwiftUI

struct MessagesView: View {
    @State private var shareText: String?
    @State private var copiedTemplateID: MessageTemplate.ID?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    MascotHeader(symbolName: "bird.fill", tint: .pink, name: "Chirpy the Bird", line: "I'll say it for you when the words won't come.")
                }
                ForEach(quickMessages) { template in
                VStack(alignment: .leading, spacing: 6) {
                    Text(template.title)
                        .font(.headline)
                    Text(template.text)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Button {
                            UIPasteboard.general.string = template.text
                            copiedTemplateID = template.id
                        } label: {
                            Label(copiedTemplateID == template.id ? "Copied" : "Copy", systemImage: copiedTemplateID == template.id ? "checkmark" : "doc.on.doc")
                        }
                        .buttonStyle(.bordered)

                        Button {
                            shareText = template.text
                        } label: {
                            Label("Send", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.bordered)
                    }
                    .font(.caption)
                }
                .padding(.vertical, 4)
                }
            }
            .navigationTitle("Say It For Me")
            .sheet(item: Binding(get: {
                shareText.map { IdentifiableString(value: $0) }
            }, set: { newValue in
                shareText = newValue?.value
            })) { wrapped in
                ShareSheet(items: [wrapped.value])
            }
        }
        .tint(.pink)
    }
}

private struct IdentifiableString: Identifiable {
    let value: String
    var id: String { value }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

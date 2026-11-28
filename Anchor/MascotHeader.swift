import SwiftUI

struct MascotHeader: View {
    let symbolName: String
    let tint: Color
    let name: String
    let line: String

    @State private var bounce = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(tint.gradient)
                    .frame(width: 52, height: 52)
                Image(systemName: symbolName)
                    .font(.system(size: 24))
                    .foregroundStyle(.white)
                    .rotationEffect(.degrees(bounce ? -8 : 8))
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline.bold())
                Text(line)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}

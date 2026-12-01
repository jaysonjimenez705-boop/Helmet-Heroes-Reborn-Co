import SwiftUI

struct TouchController: View {
    let onKey: (String, Bool) -> Void

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(spacing: 8) {
                keyButton("↑", key: "ArrowUp")
                HStack(spacing: 8) {
                    keyButton("←", key: "ArrowLeft")
                    keyButton("↓", key: "ArrowDown")
                    keyButton("→", key: "ArrowRight")
                }
            }

            Spacer()

            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    keyButton("Z", key: "z", size: 58)
                    keyButton("X", key: "x", size: 58)
                }
                keyButton("SPACE", key: " ", size: 88, height: 42)
            }
        }
        .padding(12)
        .background(Color.black.opacity(0.18))
    }

    private func keyButton(_ title: String, key: String, size: CGFloat = 48, height: CGFloat? = nil) -> some View {
        Text(title)
            .font(.system(size: title == "SPACE" ? 12 : 20, weight: .bold))
            .foregroundColor(.white)
            .frame(width: size, height: height ?? size)
            .background(Color.blue.opacity(0.78))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.65), lineWidth: 1))
            .onLongPressGesture(minimumDuration: 0, maximumDistance: 60, pressing: { pressing in
                onKey(key, pressing)
            }, perform: {})
    }
}

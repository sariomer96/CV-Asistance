import SwiftUI

struct SnackbarView: View {
    let message: String

    var body: some View {
        Text(message)
            .foregroundColor(Color.textInverse)
            .padding()
            .background(
                LinearGradient(
                    colors: [Color.neutralGray800, Color.neutralGray700],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(12)
            .padding(.horizontal, 16)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .animation(.easeInOut, value: message)
    }
}

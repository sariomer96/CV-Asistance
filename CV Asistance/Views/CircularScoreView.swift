import SwiftUI

/// Score: 0...100
struct CircularScoreView: View {
    var score: Int
    var lineWidth: CGFloat = 12
    
    @State private var animatedProgress: Double = 0

    // 0.0 .. 1.0
    private var progress: Double {
        Double(max(0, min(score, 100))) / 100.0
    }

    private var progressColor: Color {
        switch score {
        case 0..<40: return .red
        case 40..<70: return .orange
        case 70..<90: return .blue
        default: return .green
        }
    }
    
    private var progressGradient: LinearGradient {
        LinearGradient(
            colors: [
                progressColor,
                progressColor.opacity(0.7)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            // Background circle with subtle shadow
            Circle()
                .stroke(
                    Color(.systemGray5),
                    lineWidth: lineWidth
                )
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
            
            // Progress circle with gradient
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    progressGradient,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .shadow(
                    color: progressColor.opacity(0.3),
                    radius: 12,
                    x: 0,
                    y: 6
                )
                .animation(.easeOut(duration: 1.2), value: animatedProgress)

            // Center content
            VStack(spacing: 4) {
                Text("\(score)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text(scoreLabel)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
            }
        }
        .frame(width: 100, height: 100)
        .accessibilityElement(children: .combine)
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) {
                animatedProgress = progress
            }
        }
        .onChange(of: score) { newScore in
            withAnimation(.easeOut(duration: 1.2)) {
                animatedProgress = Double(newScore) / 100.0
            }
        }
    }

    private var scoreLabel: String {
        switch score {
        case 0..<40: return "Poor"
        case 40..<70: return "Fair"
        case 70..<90: return "Good"
        default: return "Excellent"
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        CircularScoreView(score: 25)
        CircularScoreView(score: 55)
        CircularScoreView(score: 85)
        CircularScoreView(score: 95)
    }
    .padding()
}


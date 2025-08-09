import SwiftUI

/// Score: 0...100
struct CircularScoreView: View {
    var score: Int
    var lineWidth: CGFloat = 12

    // 0.0 .. 1.0
    private var progress: Double {
        Double(max(0, min(score, 100))) / 100.0
    }
 
    private var progressColor: Color {
        // Hue 0.0 = red, 0.16 ~ yellow, 0.33 ~ green
        // hue = 0.33 * progress
        Color(hue: 0.33 * progress, saturation: 0.9, brightness: 0.9)
    }

    var body: some View {
        ZStack {
      
            Circle()
                .stroke(lineWidth: lineWidth)
                .opacity(0.15)
                .foregroundColor(.gray)

            
            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                .foregroundStyle(progressColor)
                .rotationEffect(.degrees(-90))
                .shadow(color: progressColor.opacity(0.25), radius: 6, x: 0, y: 2)
                .animation(.easeOut(duration: 0.6), value: progress)

     
            VStack {
                Text("\(score)%")
                    .font(.title2)
                    .bold()
                Text(scoreLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: 140, height: 140)
        .accessibilityElement(children: .combine)
 
    }

    private var scoreLabel: String {
        switch score {
        case 0..<40: return "Bad"
        case 40..<70: return "Mid"
        case 70..<90: return "Good"
        default: return "Awesome!"
        }
    }
}

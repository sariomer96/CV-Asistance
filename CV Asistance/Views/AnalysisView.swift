import SwiftUI

struct AnalysisView: View {
    @ObservedObject var resumeViewModel: ResumeViewModel
    @EnvironmentObject var store: SavedAnalysisStore
    @State private var navigateToSaved = false
    @State private var loadingRotation: Double = 0

    private let cornerRadius: CGFloat = 20
    
    // MARK: - Text Constants
    private let analyzingText = "Analyzing your CV..."
    private let analyzingSubtext = "This may take a few moments"
    private let aiAnalysisResultText = "AI Analysis Result"
    private let overallScoreText = "Overall Score"
    private let analysisDetailsText = "Analysis Details"
    private let saveAnalysisText = "Save Analysis"
    private let addCVText = "Add your CV for analysis"
    private let addCVSubtext = "Upload a CV document to get started with AI-powered analysis"

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    // Background gradient
                    LinearGradient(
                        colors: [
                            Color(.systemBackground),
                            Color(.systemGray6).opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        // Header with bookmark button
                        headerView(geometry: geometry)
                        
                        if resumeViewModel.isAnalyzing {
                            loadingView(geometry: geometry)
                        } else if !resumeViewModel.analysisResult.isEmpty {
                            analysisResultView(geometry: geometry)
                        } else if resumeViewModel.cvText.isEmpty {
                            emptyStateView(geometry: geometry)
                        }
                        
                        Spacer()
                    }
                }
            }
        }
        .onAppear {
            // Start loading animation
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                loadingRotation = 360
            }
        }
    }
    
    // MARK: - Responsive Padding
    private func responsivePadding(_ geometry: GeometryProxy) -> CGFloat {
        let width = geometry.size.width
        if width < 375 { return 12 }      // iPhone SE, small devices
        else if width < 414 { return 16 } // iPhone 12/13/14
        else if width < 768 { return 20 } // iPhone Pro Max, small iPad
        else { return 24 }                // iPad and larger
    }
    
    // MARK: - Responsive Font Size
    private func responsiveFontSize(_ baseSize: CGFloat, geometry: GeometryProxy) -> CGFloat {
        let width = geometry.size.width
        if width < 375 { return baseSize * 0.9 }
        else if width < 414 { return baseSize }
        else if width < 768 { return baseSize * 1.1 }
        else { return baseSize * 1.2 }
    }
    
    // MARK: - Bottom Bar Height
    private func bottomBarHeight(_ geometry: GeometryProxy) -> CGFloat {
        let width = geometry.size.width
        if width < 768 { return 140 } // iPhone
        else { return 100 }           // iPad
    }
    
    // MARK: - Header View
    private func headerView(geometry: GeometryProxy) -> some View {
        HStack {
            Spacer()
            NavigationLink(destination: SavedAnalysesView().environmentObject(store)) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(
                            width: responsiveFontSize(50, geometry: geometry),
                            height: responsiveFontSize(50, geometry: geometry)
                        )
                        .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    Image(systemName: "bookmark.fill")
                        .font(.system(
                            size: responsiveFontSize(20, geometry: geometry),
                            weight: .medium
                        ))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, responsivePadding(geometry))
        .padding(.top, responsivePadding(geometry))
    }
    
    // MARK: - Loading View
    private func loadingView(geometry: GeometryProxy) -> some View {
        VStack(spacing: responsiveFontSize(20, geometry: geometry)) {
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.blue.opacity(0.2), lineWidth: responsiveFontSize(8, geometry: geometry))
                    .frame(
                        width: responsiveFontSize(80, geometry: geometry),
                        height: responsiveFontSize(80, geometry: geometry)
                    )
                
                // Animated progress circle
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(
                            lineWidth: responsiveFontSize(8, geometry: geometry),
                            lineCap: .round
                        )
                    )
                    .frame(
                        width: responsiveFontSize(80, geometry: geometry),
                        height: responsiveFontSize(80, geometry: geometry)
                    )
                    .rotationEffect(.degrees(loadingRotation))
                
  
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(Color.blue)
                            .frame(
                                width: responsiveFontSize(8, geometry: geometry),
                                height: responsiveFontSize(8, geometry: geometry)
                            )
                            .scaleEffect(1.0)
                            .animation(
                                .easeInOut(duration: 0.6)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.2),
                                value: UUID()
                            )
                    }
                }
            }
            
            VStack(spacing: responsiveFontSize(12, geometry: geometry)) {
                Text(analyzingText)
                    .font(.system(
                        size: responsiveFontSize(22, geometry: geometry),
                        weight: .medium
                    ))
                    .foregroundColor(.primary)
                
                Text(analyzingSubtext)
                    .font(.system(
                        size: responsiveFontSize(16, geometry: geometry)
                    ))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.top, responsiveFontSize(60, geometry: geometry))
    }
    
    // MARK: - Analysis Result View
    private func analysisResultView(geometry: GeometryProxy) -> some View {
        ScrollView {
            VStack(spacing: responsiveFontSize(24, geometry: geometry)) {
                // Title and Score Section
                VStack(spacing: responsiveFontSize(4, geometry: geometry)) {
                    Text(aiAnalysisResultText)
                        .font(.system(
                            size: responsiveFontSize(28, geometry: geometry),
                            weight: .bold
                        ))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    
                    if let score = resumeViewModel.score {
                        HStack(spacing: responsiveFontSize(20, geometry: geometry)) {
                            CircularScoreView(score: score)
                                .scaleEffect(0.75)
                            
                            VStack(alignment: .leading, spacing: responsiveFontSize(4, geometry: geometry)) {
                                Text(overallScoreText)
                                    .font(.system(
                                        size: responsiveFontSize(18, geometry: geometry),
                                        weight: .medium
                                    ))
                                    .foregroundColor(.secondary)
                                
                                Text("\(score)/100")
                                    .font(.system(
                                        size: responsiveFontSize(22, geometry: geometry),
                                        weight: .bold
                                    ))
                                    .foregroundColor(.primary)
                            }
                        }
                        .padding(.vertical, responsiveFontSize(4, geometry: geometry))
                    }
                }
                .padding(.top, responsiveFontSize(20, geometry: geometry))
                
                // Analysis Text Card
                VStack(alignment: .leading, spacing: responsiveFontSize(16, geometry: geometry)) {
                    HStack {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(
                                size: responsiveFontSize(22, geometry: geometry)
                            ))
                            .foregroundColor(.blue)
                        
                        Text(analysisDetailsText)
                            .font(.system(
                                size: responsiveFontSize(20, geometry: geometry),
                                weight: .semibold
                            ))
                        
                        Spacer()
                    }
                    
                    Text(resumeViewModel.analysisResult)
                        .font(.system(
                            size: responsiveFontSize(16, geometry: geometry)
                        ))
                        .lineSpacing(6)
                        .padding(.horizontal, 4)
                }
                .padding(responsiveFontSize(28, geometry: geometry))
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
                )
                .padding(.horizontal, responsivePadding(geometry))
                
                // Save Button
                Button(action: {
                    resumeViewModel.updateStore(store)
                    resumeViewModel.saveAnalysis()
                    navigateToSaved = true
                }) {
                    HStack(spacing: responsiveFontSize(12, geometry: geometry)) {
                        Image(systemName: "bookmark.circle.fill")
                            .font(.system(
                                size: responsiveFontSize(22, geometry: geometry)
                            ))
                        
                        Text(saveAnalysisText)
                            .font(.system(
                                size: responsiveFontSize(18, geometry: geometry),
                                weight: .semibold
                            ))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: responsiveFontSize(56, geometry: geometry))
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .blue.opacity(0.3), radius: 15, x: 0, y: 8)
                }
                .padding(.horizontal, responsivePadding(geometry))
                .padding(.bottom, bottomBarHeight(geometry) - 40)
                
                // Hidden Navigation Link
                NavigationLink(
                    destination: SavedAnalysesView().environmentObject(store),
                    isActive: $navigateToSaved,
                    label: { EmptyView() }
                )
            }
        }
    }
    
    // MARK: - Empty State View
    private func emptyStateView(geometry: GeometryProxy) -> some View {
        VStack(spacing: responsiveFontSize(24, geometry: geometry)) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue.opacity(0.1), .blue.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(
                        width: responsiveFontSize(120, geometry: geometry),
                        height: responsiveFontSize(120, geometry: geometry)
                    )
                
                Image(systemName: "doc.on.doc")
                    .font(.system(
                        size: responsiveFontSize(50, geometry: geometry),
                        weight: .light
                    ))
                    .foregroundColor(.blue)
            }
            
            VStack(spacing: responsiveFontSize(12, geometry: geometry)) {
                Text(addCVText)
                    .font(.system(
                        size: responsiveFontSize(22, geometry: geometry),
                        weight: .semibold
                    ))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text(addCVSubtext)
                    .font(.system(
                        size: responsiveFontSize(16, geometry: geometry)
                    ))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, responsiveFontSize(40, geometry: geometry))
            }
            
            Spacer()
                .frame(height: bottomBarHeight(geometry) + 40)
        }
        .padding(.horizontal, responsivePadding(geometry))
    }
}

#Preview {
    AnalysisView(resumeViewModel: ResumeViewModel(store: SavedAnalysisStore()))
        .environmentObject(SavedAnalysisStore())
}

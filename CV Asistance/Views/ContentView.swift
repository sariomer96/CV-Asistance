

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showAddScreen = false
    @EnvironmentObject var savedAnalysisStore: SavedAnalysisStore
    @StateObject private var viewModel: ResumeViewModel
    @State private var showFilePicker = false
    private var padding = 8.0
    
    // MARK: - Text Constants
    private let analyseText = "Analyse"
    private let aiChatText = "AI Chat"
    private let errorText = "Error: "

    init() {
        self._viewModel = StateObject(wrappedValue: ResumeViewModel(store: SavedAnalysisStore()))
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            let notchRadius = width * 0.095
            let plusButtonSize = notchRadius * 2
            let horizontalPadding = width * 0.1
            let spacerWidth = plusButtonSize * 2

            ZStack {
                VStack {
                    if selectedTab == 0 {
                        AnalysisView(resumeViewModel: viewModel)
                    } else if selectedTab == 1 {
                        ChatView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))

                VStack {
                    Spacer()
                    ZStack {
                        // Enhanced Tab Bar Background
                        TabBarShape(notchRadius: notchRadius)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(.systemBackground),
                                        Color(.systemGray6).opacity(0.8)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(
                                TabBarShape(notchRadius: notchRadius)
                                    .stroke(
                                        LinearGradient(
                                            colors: [
                                                Color(.systemGray4).opacity(0.3),
                                                Color(.systemGray5).opacity(0.1)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 0.5
                                    )
                            )
                            .shadow(
                                color: .black.opacity(0.08),
                                radius: 20,
                                x: 0,
                                y: -8
                            )
                            .frame(height: plusButtonSize * 0.85)

                        HStack {
                            // Analyse Tab Button
                            Button(action: { 
                                withAnimation(.easeInOut(duration: 0.35)) {
                                    selectedTab = 0
                                }
                            }) {
                                VStack(spacing: 6) {
                                    Image(systemName: "chart.bar.doc.horizontal.fill")
                                        .font(.system(size: notchRadius * 0.7, weight: .medium))
                                        .foregroundColor(selectedTab == 0 ? .white : .gray)
                                        .frame(width: notchRadius * 1.2, height: notchRadius * 1.2)
                                        .background {
                                            if selectedTab == 0 {
                                                Circle()
                                                    .fill(
                                                        AnyShapeStyle(
                                                            LinearGradient(
                                                                colors: [.blue, .blue.opacity(0.8)],
                                                                startPoint: .topLeading,
                                                                endPoint: .bottomTrailing
                                                            )
                                                        )
                                                    )
                                            } else {
                                                Circle()
                                                    .fill(AnyShapeStyle(Color(.systemGray5)))
                                            }
                                        }
                                        .shadow(
                                            color: selectedTab == 0 ? .blue.opacity(0.3) : .clear,
                                            radius: 8,
                                            x: 0,
                                            y: 4
                                        )
                                    
                                    Text(analyseText)
                                        .font(.system(size: notchRadius * 0.4, weight: .medium))
                                        .foregroundColor(selectedTab == 0 ? .blue : .gray)
                                }
                                .scaleEffect(selectedTab == 0 ? 1.05 : 1.0)
                                .animation(.easeInOut(duration: 0.2), value: selectedTab)
                            }
                            .buttonStyle(.plain)

                            Spacer()
                                .frame(width: spacerWidth)

                            // AI Chat Tab Button
                            Button(action: { 
                                withAnimation(.easeInOut(duration: 0.35)) {
                                    selectedTab = 1
                                }
                            }) {
                                VStack(spacing: 6) {
                                    Image(systemName: "ellipsis.message")
                                        .font(.system(size: notchRadius * 0.7, weight: .medium))
                                        .foregroundColor(selectedTab == 1 ? .white : .gray)
                                        .frame(width: notchRadius * 1.2, height: notchRadius * 1.2)
                                        .background {
                                            if selectedTab == 1 {
                                                Circle()
                                                    .fill(
                                                        AnyShapeStyle(
                                                            LinearGradient(
                                                                colors: [.blue, .blue.opacity(0.8)],
                                                                startPoint: .topLeading,
                                                                endPoint: .bottomTrailing
                                                            )
                                                        )
                                                    )
                                            } else {
                                                Circle()
                                                    .fill(AnyShapeStyle(Color(.systemGray5)))
                                            }
                                        }
                                        .shadow(
                                            color: selectedTab == 1 ? .blue.opacity(0.3) : .clear,
                                            radius: 8,
                                            x: 0,
                                            y: 4
                                        )
                                    
                                    Text(aiChatText)
                                        .font(.system(size: notchRadius * 0.4, weight: .medium))
                                        .foregroundColor(selectedTab == 1 ? .blue : .gray)
                                }
                                .scaleEffect(selectedTab == 1 ? 1.05 : 1.0)
                                .animation(.easeInOut(duration: 0.2), value: selectedTab)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, horizontalPadding)

                        // Enhanced Plus Button
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) {
                                showFilePicker = true
                            }
                        }) {
                            ZStack {
                                // Outer glow
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.blue.opacity(0.1), .blue.opacity(0.1)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: plusButtonSize * 1.3, height: plusButtonSize * 1.3)
                                    .blur(radius: 1)
                                
                                // Main button
                                Image(systemName: "doc.fill.badge.plus")
                                    .font(.system(size: notchRadius, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: plusButtonSize, height: plusButtonSize)
                                    .background(
                                        LinearGradient(
                                            colors: [.blue, .blue.opacity(0.8)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .clipShape(Circle())
                                    .shadow(
                                        color: .blue.opacity(0.2),
                                        radius: 15
                                       
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                LinearGradient(
                                                    colors: [.white.opacity(0.3), .clear],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1
                                            )
                                    )
                            }
                        }
                        .offset(y: -notchRadius * 0.95)
                        .scaleEffect(showFilePicker ? 0.95 : 1.0)
                        .animation(.easeInOut(duration: 0.2), value: showFilePicker)
                        .sheet(isPresented: $showFilePicker) {
                            CVFilePicker { extractedText, fileName in
                                viewModel.cvText = extractedText
                                viewModel.cvName = fileName

                                if selectedTab != 0 {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        selectedTab = 0
                                    }
                                }
                                Task {
                                    do {
                                        try await viewModel.analyzeCV()
                                    } catch {
                                        print("\(errorText)\(error.localizedDescription)")
                                    }
                                }
                            }
                        }
                    }
                }

                if viewModel.showSnackbar {
                    VStack {
                        Spacer()
                        SnackbarView(message: viewModel.snackbarMessage)
                    }
                    .padding(.bottom, padding * 5.5)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
                }
            }
        }
        .onAppear {
            viewModel.updateStore(savedAnalysisStore)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SavedAnalysisStore())
}

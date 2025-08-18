

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showAddScreen = false
    @StateObject var viewModel = ResumeViewModel(store: SavedAnalysisStore())
    @State private var showFilePicker = false
    private var padding = 8.0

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
                        TabBarShape(notchRadius: notchRadius)
                            .fill(Color(.systemGray6))
                            .shadow(radius: 4)
                            .frame(height: plusButtonSize * 0.85)

                        HStack {
                            Button(action: { selectedTab = 0 }) {
                                VStack(spacing: 4) {
                                    Image(systemName: "chart.bar.doc.horizontal.fill")
                                        .font(.system(size: notchRadius * 0.7))
                                    Text("Analyse")
                                        .font(.system(size: notchRadius * 0.4))
                                }
                                .foregroundColor(selectedTab == 0 ? .blue : .gray)
                                .padding(.top, padding)
                            }

                            Spacer()
                                .frame(width: spacerWidth)

                            Button(action: { selectedTab = 1 }) {
                                VStack(spacing: 4) {
                                    Image(systemName: "ellipsis.message")
                                        .font(.system(size: notchRadius * 0.7))
                                    Text("AI Chat")
                                        .font(.system(size: notchRadius * 0.4))
                                }
                                .foregroundColor(selectedTab == 1 ? .blue : .gray)
                                .padding(.top, padding)
                            }
                        }
                        .padding(.horizontal, horizontalPadding)

                        Button(action: {
                            showFilePicker = true
                        }) {
                            Image(systemName: "doc.fill.badge.plus")
                                .font(.system(size: notchRadius))
                                .foregroundColor(.white)
                                .frame(width: plusButtonSize, height: plusButtonSize)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .offset(y: -notchRadius * 0.95)
                        .sheet(isPresented: $showFilePicker) {
                            CVFilePicker { extractedText, fileName in
                                viewModel.cvText = extractedText
                                viewModel.cvName = fileName

                                if selectedTab != 0 {
                                    selectedTab = 0
                                }
                                Task {
                                    do {
                                        try await viewModel.analyzeCV()
                                    } catch {
                                        print("Error: \(error.localizedDescription)")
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
    }
}

#Preview {
    ContentView()
}

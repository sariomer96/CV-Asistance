import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showAddScreen = false
    @StateObject var viewModel = ResumeViewModel()
    @State private var showFilePicker = false
    
    // Snackbar kontrol
    @State private var showSnackbar = false
    @State private var snackbarMessage = ""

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
                        HomeView(resumeViewModel: viewModel)
                    } else if selectedTab == 1 {
                        SettingsView()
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
                                    Text("Analiz")
                                        .font(.system(size: notchRadius * 0.4))
                                }
                                .foregroundColor(selectedTab == 0 ? .blue : .gray)
                                .padding(.top, 8)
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
                                .padding(.top, 8)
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
                            CVFilePicker { extractedText in
                                viewModel.cvText = extractedText
                                print(extractedText)
                                Task {
                                    do {
                                        try await viewModel.analyzeCV()
                                    } catch {
                                        print("Hata oluştu: \(error.localizedDescription)")
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Snackbar ekranın altında gösterilir
                if showSnackbar {
                    VStack {
                        Spacer()
                        SnackbarView(message: snackbarMessage)
                    }
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
                }
            }
            // errorMessage değişimini takip et, snackbar göster
            .onChange(of: viewModel.errorMessage) { newValue in
                if let error = newValue, !error.isEmpty {
                    snackbarMessage = error
                    withAnimation {
                        showSnackbar = true
                    }
                   
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        withAnimation {
                            showSnackbar = false
                        }
                        viewModel.errorMessage = nil
                    }
                }
            }
        }
    }
}

// Notch yarıçapını parametre olarak alan shape
struct TabBarShape: Shape {
    var notchRadius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let centerWidth = rect.width / 2
        
        var path = Path()
        
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: centerWidth - notchRadius, y: 0))
        
        path.addArc(center: CGPoint(x: centerWidth, y: 0),
                    radius: notchRadius * 1.25,
                    startAngle: .degrees(180),
                    endAngle: .degrees(0),
                    clockwise: true)
        
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        
        return path
    }
}

struct HomeView: View {
    @ObservedObject  var resumeViewModel: ResumeViewModel
    private let padding:CGFloat = 8
    var body: some View {
        VStack {
            
            if resumeViewModel.isAnalyzing {
                ProgressView("Analyzing...")
                    .padding()
            }
            if !resumeViewModel.analysisResult.isEmpty {
                ZStack {
                    HStack {
                        Spacer()
                        Text("AI Analysis Result")
                            .font(.title3)
                            .padding(.top)
                        Spacer()
                    }
                    
                    HStack {
                        Spacer()
                        if let score = resumeViewModel.score {
                            CircularScoreView(score: score)
                                .padding()
                        }
                    }
                }
                .frame(maxWidth: .infinity)


               
                ScrollView {
                    Text(resumeViewModel.analysisResult)
                         
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }.padding(.bottom, padding * 16)
                    .padding(.top, padding * 3)
                    .padding(.leading, padding)
                    .padding(.trailing, padding)
            } else {
                if resumeViewModel.cvText.isEmpty {
                    Group {
                        Image(systemName: "doc.on.doc")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 70, height: 70)
                            .foregroundColor(.gray)
                        .padding()
                        Text("Add your CV for analysis")
                            .font(.title2)
                    }
                }
           
                    
              
            }
            
             
           
            
        }
    }
}
struct SettingsView: View {
    var body: some View {
        
        Text("AI Chat")
            .font(.largeTitle)
    }
}

 

#Preview {
    ContentView()
}

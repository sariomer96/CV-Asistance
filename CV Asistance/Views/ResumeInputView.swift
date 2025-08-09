import SwiftUI

struct ResumeInputView: View {
    @StateObject private var viewModel = ResumeViewModel()
    @State private var showFilePicker = false
   

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Button("PDF veya DOCX Yükle") {
                    showFilePicker = true
                }
                .sheet(isPresented: $showFilePicker) {
                    CVFilePicker { extractedText in
                        viewModel.cvText = extractedText
                    }
                }


                Text("CV Metni")
                    .font(.headline)

                TextEditor(text: $viewModel.cvText)
                    .frame(height: 200)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )

                if viewModel.isAnalyzing {
                    ProgressView("Analiz ediliyor...")
                        .padding()
                }

                Button("CV'yi Analiz Et") {
                    Task {
                        do {
                           let res =  try await viewModel.analyzeCV()
                     
                           
                        } catch {
                            print("Hata oluştu: \(error.localizedDescription)")
                        }
                    }

//                    Task {
//                        await viewModel.analyzeCV()
//                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isAnalyzing)

                if !viewModel.analysisResult.isEmpty {
                    Text("AI Analizi")
                        .font(.title3)
                        .padding(.top)

                    ScrollView {
                        Text(viewModel.analysisResult)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.footnote)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("ResumeAI")
        }
        if let score = viewModel.score {
            CircularScoreView(score: score)
                .padding()
        }

    }
}

#Preview {
    ResumeInputView()
}


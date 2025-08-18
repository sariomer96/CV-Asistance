import SwiftUI

struct AnalysisView: View {
    @ObservedObject var resumeViewModel: ResumeViewModel
    @EnvironmentObject var store: SavedAnalysisStore

    private let padding: CGFloat = 8

    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    Spacer()

                    Group {
                        VStack {
                            NavigationLink(destination: SavedAnalysesView()) {
                                Image(systemName: "bookmark.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 45, height: 45)
                                    .foregroundColor(.blue)
                                    .shadow(radius: 5)
                                    .contentShape(Rectangle())
                                    .padding(padding)
                            }
                            .buttonStyle(.plain)
                        }

                    }.padding(.trailing, padding * 2)
                }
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

                    VStack {
                        ScrollView {
                            Text(resumeViewModel.analysisResult)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }

                        Button(action: {
                            resumeViewModel.saveAnalysis()

                        }) {
                            Text("Save")
                                .font(.title2)
                        }
                    }
                    .padding(.bottom, padding * 16)
                    .padding(.top, padding * 1.1)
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
                Spacer()
            }
        }
    }
}

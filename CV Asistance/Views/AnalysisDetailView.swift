//
//  AnalysisDetailView.swift
//  CV Asistance
//
//  Created by Omer on 18.08.2025.
//

import SwiftUI

struct AnalysisDetailView: View {
    let analysis: SavedAnalysis
    
    // MARK: - Text Constants
    private let cvAnalysisText = "CV Analysis"
    private let analysisDetailsText = "Analysis Details"
    private let savedTitle = "Saved"
    
    var body: some View {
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
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Card
                        headerCard(geometry: geometry)
                        
                        // Analysis Content Card
                        analysisContentCard(geometry: geometry)
                        
                        // Bottom spacing for safe area
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, responsivePadding(geometry))
                    .padding(.top, responsivePadding(geometry))
                }
            }
        }
        .navigationTitle(analysis.cvName)
        .navigationBarTitleDisplayMode(.large)
    }
    
    // MARK: - Responsive Functions
    private func responsivePadding(_ geometry: GeometryProxy) -> CGFloat {
        let width = geometry.size.width
        if width < 375 { return 16 }
        else if width < 414 { return 20 }
        else if width < 768 { return 24 }
        else { return 32 }
    }
    
    private func responsiveFontSize(_ baseSize: CGFloat, geometry: GeometryProxy) -> CGFloat {
        let width = geometry.size.width
        if width < 375 { return baseSize * 0.9 }
        else if width < 414 { return baseSize }
        else if width < 768 { return baseSize * 1.1 }
        else { return baseSize * 1.2 }
    }
    
    // MARK: - Header Card
    private func headerCard(geometry: GeometryProxy) -> some View {
        VStack(spacing: 16) {
            HStack {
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
                    
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(
                            size: responsiveFontSize(24, geometry: geometry),
                            weight: .medium
                        ))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(cvAnalysisText)
                        .font(.system(
                            size: responsiveFontSize(24, geometry: geometry),
                            weight: .bold
                        ))
                        .foregroundColor(.primary)
                    
                    Text(analysis.cvName)
                        .font(.system(
                            size: responsiveFontSize(18, geometry: geometry),
                            weight: .medium
                        ))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            HStack {
                Label(
                    analysis.date.formatted(date: .abbreviated, time: .shortened),
                    systemImage: "calendar"
                )
                .font(.system(
                    size: responsiveFontSize(14, geometry: geometry)
                ))
                .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
        )
    }
    
    // MARK: - Analysis Content Card
    private func analysisContentCard(geometry: GeometryProxy) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(systemName: "chart.bar.doc.horizontal")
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
            
            Text(analysis.analysisText)
                .font(.system(
                    size: responsiveFontSize(16, geometry: geometry)
                ))
                .lineSpacing(8)
                .foregroundColor(.primary)
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
        )
    }
}

#Preview {
    NavigationView {
        AnalysisDetailView(
            analysis: SavedAnalysis(
                cvName: "Sample CV",
                analysisText: "This is a sample analysis text that demonstrates the layout and styling of the AnalysisDetailView. It includes multiple paragraphs to show how the text flows and how the responsive design adapts to different screen sizes."
            )
        )
    }
}

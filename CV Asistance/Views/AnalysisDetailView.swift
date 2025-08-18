//
//  AnalysisDetailView.swift
//  CV Asistance
//
//  Created by Omer on 18.08.2025.
//

import SwiftUI

 struct AnalysisDetailView: View {
    let analysis: SavedAnalysis
    private var padding = 8.0
    
   
    init(analysis: SavedAnalysis) {
        self.analysis = analysis
    }

    var body: some View {
        ScrollView {
            Text(analysis.analysisText)

        }.padding(.bottom, padding * 15)
            .padding(.leading,  padding * 2)
            .padding(.trailing,  padding * 2)
            .padding(.top,  padding * 3)
            .navigationTitle(analysis.cvName)
            .navigationBarTitleDisplayMode(.inline)
    }
}

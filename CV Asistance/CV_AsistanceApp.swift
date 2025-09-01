//
//  CV_AsistanceApp.swift
//  CV Asistance
//
//  Created by Omer on 8.08.2025.
//

import SwiftUI

@main
struct CV_AsistanceApp: App {
    @StateObject private var chatVM = ChatViewModel()
    @StateObject private var savedAnalysisStore = SavedAnalysisStore()

    var body: some Scene {
        WindowGroup {
        
            ContentView()
                .environmentObject(chatVM)
                .environmentObject(savedAnalysisStore)
   
          
        }
    }
}

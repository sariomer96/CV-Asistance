//
//  ChatViewModel.swift
//  CV Asistance
//
//  Created by Omer on 9.08.2025.
//
 

import SwiftUI

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: String  
    let content: String
}

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isLoading = false
    
    private let aiService = AIService()
    
    func sendMessage(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        messages.append(ChatMessage(role: "user", content: trimmed))
        isLoading = true
        
        do {
            let response = try await aiService.simplePrompt(trimmed)
            messages.append(ChatMessage(role: "assistant", content: response))
        } catch {
            messages.append(ChatMessage(role: "assistant", content: "❌ Hata: \(error.localizedDescription)"))
        }
        
        isLoading = false
    }
}

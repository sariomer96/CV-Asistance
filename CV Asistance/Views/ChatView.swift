import SwiftUI

struct ChatView: View {
    @EnvironmentObject private var viewModel: ChatViewModel
    @State private var inputText: String = ""
    
    // MARK: - Text Constants
    private let typeMessageText = "Type your message..."
    private let youText = "You"
    private let aiAssistantText = "AI Assistant"
    private let aiChatTitle = "AI Chat"

    var body: some View {
        GeometryReader { geometry in
            ZStack {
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
                    // Chat Messages
                    chatMessagesView(geometry: geometry)
                    
                    // Input Area
                    inputAreaView(geometry: geometry)
                }
            }
        }
        .navigationTitle(aiChatTitle)
        .navigationBarTitleDisplayMode(.large)
    }
    
    // MARK: - Responsive Functions
    private func responsivePadding(_ geometry: GeometryProxy) -> CGFloat {
        let width = geometry.size.width
        if width < 375 { return 16 }      // iPhone SE
        else if width < 414 { return 20 } // iPhone 12/13/14
        else if width < 768 { return 24 } // iPhone Pro Max
        else { return 32 }                // iPad
    }
    
    private func responsiveFontSize(_ baseSize: CGFloat, geometry: GeometryProxy) -> CGFloat {
        let width = geometry.size.width
        if width < 375 { return baseSize * 0.9 }
        else if width < 414 { return baseSize }
        else if width < 768 { return baseSize * 1.1 }
        else { return baseSize * 1.2 }
    }
    
    // MARK: - Chat Messages View
    private func chatMessagesView(geometry: GeometryProxy) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(viewModel.messages) { msg in
                        messageView(msg, geometry: geometry)
                            .id(msg.id)
                    }
                }
                .padding(.horizontal, responsivePadding(geometry))
                .padding(.top, responsivePadding(geometry))
                .padding(.bottom, 80)
            }
            .onChange(of: viewModel.messages.count) { oldValue, newValue in
                if let lastID = viewModel.messages.last?.id {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo(lastID, anchor: .bottom)
                    }
                }
            }
        }
    }
    
    // MARK: - Input Area View
    private func inputAreaView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // Divider
            Rectangle()
                .fill(Color(.systemGray5))
                .frame(height: 0.5)
            
            HStack(spacing: 16) {
                // Text Field
                HStack {
                    TextField(typeMessageText, text: $inputText)
                        .font(.system(
                            size: responsiveFontSize(16, geometry: geometry)
                        ))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color(.systemGray6))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color(.systemGray4), lineWidth: 1)
                        )
                        .disabled(viewModel.isLoading)
                    
                    // Send Button
                    Button {
                        Task {
                            await viewModel.sendMessage(inputText)
                            inputText = ""
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(
                                    inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading
                                    ? AnyShapeStyle(Color(.systemGray4))
                                    : AnyShapeStyle(LinearGradient(
                                        colors: [.blue, .blue.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ))
                                )
                                .frame(
                                    width: responsiveFontSize(44, geometry: geometry),
                                    height: responsiveFontSize(44, geometry: geometry)
                                )
                                .shadow(
                                    color: inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading
                                    ? .clear
                                    : .blue.opacity(0.3),
                                    radius: 8,
                                    x: 0,
                                    y: 4
                                )
                            
                            Image(systemName: "paperplane.fill")
                                .font(.system(
                                    size: responsiveFontSize(18, geometry: geometry),
                                    weight: .medium
                                ))
                                .foregroundColor(.white)
                        }
                    }
                    .disabled(viewModel.isLoading || inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .scaleEffect(
                        inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading ? 0.9 : 1.0
                    )
                    .animation(.easeInOut(duration: 0.2), value: inputText)
                }
            }
            .padding(.horizontal, responsivePadding(geometry))
            .padding(.vertical, 16)
            .background(
                Color(.systemBackground)
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: -5)
            )
        }
        .padding(.bottom, geometry.size.height * 0.17)
        .background(Color(.systemBackground))
    }
    
    // MARK: - Message View
    @ViewBuilder
    private func messageView(_ message: ChatMessage, geometry: GeometryProxy) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.role == "user" {
                Spacer(minLength: 60)
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .font(.system(
                            size: responsiveFontSize(16, geometry: geometry)
                        ))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        colors: [.blue, .blue.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .shadow(color: .blue.opacity(0.2), radius: 8, x: 0, y: 4)
                    
                    Text(youText)
                        .font(.system(
                            size: responsiveFontSize(12, geometry: geometry),
                            weight: .medium
                        ))
                        .foregroundColor(.secondary)
                        .padding(.trailing, 4)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.content)
                        .font(.system(
                            size: responsiveFontSize(16, geometry: geometry)
                        ))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemGray6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color(.systemGray4), lineWidth: 0.5)
                                )
                        )
                        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(
                                size: responsiveFontSize(12, geometry: geometry)
                            ))
                            .foregroundColor(.blue)
                        
                        Text(aiAssistantText)
                            .font(.system(
                                size: responsiveFontSize(12, geometry: geometry),
                                weight: .medium
                            ))
                            .foregroundColor(.secondary)
                    }
                    .padding(.leading, 4)
                }
                
                Spacer(minLength: 60)
            }
        }
        .opacity(viewModel.isLoading && message == viewModel.messages.last ? 0.6 : 1.0)
        .animation(.easeInOut(duration: 0.3))
    }
}


struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ChatView()
                .environmentObject(ChatViewModel.preview)
        }
    }
}

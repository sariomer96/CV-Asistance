import SwiftUI

struct ChatView: View {
    @EnvironmentObject private var viewModel: ChatViewModel
    @State private var inputText: String = ""
    private var padding = 8.0
    var body: some View {
        VStack {
            ZStack {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 10) {
                            ForEach(viewModel.messages) { msg in
                                messageView(msg)
                                    .id(msg.id)
                            }
                        }
                        .padding()
                    }
                    .background(Color(hex: "#f4f6fb"))
                    .onChange(of: viewModel.messages.count) { _ in
                        if let lastID = viewModel.messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                }.padding(.bottom, padding * 20.5)
                    .padding(.leading, padding)
                    .padding(.trailing, padding)

                VStack {
                    Spacer()
                    HStack {
                        TextField("Message...", text: $inputText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .disabled(viewModel.isLoading)

                        Button {
                            Task {
                                await viewModel.sendMessage(inputText)
                                inputText = ""
                            }
                        } label: {
                            Image(systemName: "paperplane.fill")
                                .font(.title2)
                        }
                        .disabled(viewModel.isLoading || inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.bottom, padding * 16)
                    .padding(.leading, padding)
                    .padding(.trailing, padding)
                }
            }
        }
        .navigationTitle("AI Chat")
    }

    @ViewBuilder
    private func messageView(_ message: ChatMessage) -> some View {
        HStack {
            if message.role == "user" {
                Spacer()
                Text(message.content)
                    .padding(10)
                    .background(Color.blue.opacity(0.7))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .frame(maxWidth: 250, alignment: .trailing)
                    .padding(.bottom,padding * 3)
            } else {
                Text(message.content)
                    .padding(10)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.black)
                    .cornerRadius(10)
                    .frame(maxWidth: 250, alignment: .leading)
                Spacer()
            }
        }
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

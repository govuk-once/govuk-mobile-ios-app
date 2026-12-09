import SwiftUI

struct ChatExampleQuestionsView: View {
    let viewModel: ChatExampleQuestionsViewModel
    let askQuestion: (AskQuestionRequest) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(.Chat.exampleQuestionsTitle)
                .font(.govUK.body)
                .foregroundStyle(Color(UIColor.govUK.text.secondary))
                .padding(.horizontal, 16)
                .accessibilityHidden(true)
            exampleQuestionButtons
                .padding(.trailing, 44)
        }
        .onAppear {
            viewModel.trackEcommerce()
        }
    }

    private var exampleQuestionButtons: some View {
        VStack(spacing: 12) {
            ForEach(
                Array(viewModel.exampleQuestions.enumerated()), id: \.offset
            ) { index, question in
                Button {
                    askQuestion(.suggestion(question: question.body))
                    viewModel.trackEcommerceItemSelected(
                        text: question.body,
                        index: index + 1
                    )
                } label: {
                    Text(question.body)
                        .font(.govUK.body)
                        .foregroundStyle(Color(UIColor.govUK.text.link))
                        .multilineTextAlignment(.leading)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(UIColor.govUK.fills.surfaceCardDefault))
                        .roundedBorder(
                            cornerRadius: 18,
                            borderColor: Color(UIColor.govUK.text.link),
                            borderWidth: 1
                        )
                        .accessibilityLabel(question.accessibilityLabel)
                }
            }
        }
    }
}

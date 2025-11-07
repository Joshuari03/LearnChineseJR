import SwiftUI

struct SessionSummaryView: View {
    let correctAnswers: Int
    let incorrectAnswers: Int
    let totalCards: Int
    
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        VStack(spacing: 20) {
            Text("Session Complete!")
                .font(.largeTitle)
                .fontWeight(.bold)

            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                    Text("Correct: \(correctAnswers)")
                }
                HStack {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                    Text("Incorrect: \(incorrectAnswers)")
                }
                HStack {
                    Image(systemName: "sum").foregroundColor(.blue)
                    Text("Total: \(totalCards)")
                }
            }
            .font(.title2)
            
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Text("Done")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()
        }
        .padding()
    }
}

import SwiftUI



struct FlashcardView: View {
    let deckName: String
    @Environment(\.presentationMode) var presentationMode
    let flashcards: [Flashcard]
    
    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var showPinyin = true
    
    @State private var correctAnswers = 0
    @State private var incorrectAnswers = 0
    @State private var showingSummary = false

    var body: some View {
        VStack {
            Text("\(currentIndex + 1) / \(flashcards.count)")
                .font(.headline)
                .padding(.bottom, 5)

            HStack(spacing: 20) {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                    Text("\(correctAnswers)")
                }
                HStack {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                    Text("\(incorrectAnswers)")
                }
            }
            .font(.title2)
            .padding(.bottom)

            ZStack {
                FlashcardFront(
                    character: flashcards[currentIndex].character,
                    pinyin: flashcards[currentIndex].pinyin,
                    showPinyin: showPinyin
                )
                .opacity(isFlipped ? 0 : 1)
                
                FlashcardBack(translation: flashcards[currentIndex].translation)
                    .opacity(isFlipped ? 1 : 0)
            }
            .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            .onTapGesture {
                withAnimation {
                    isFlipped.toggle()
                }
            }
            
            if isFlipped {
                HStack(spacing: 40) {
                    Button(action: { markAnswer(correct: false) }) {
                        Image(systemName: "xmark")
                            .padding()
                            .background(Color.red)
                            .foregroundColor(.white)
                            .font(.largeTitle)
                            .clipShape(Circle())
                    }
                    
                    Button(action: { markAnswer(correct: true) }) {
                        Image(systemName: "checkmark")
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .font(.largeTitle)
                            .clipShape(Circle())
                    }
                }
                .padding()
                .frame(height: 90)
            } else {
                HStack {
                    Spacer()
                }
                .padding()
                .frame(height: 90)
            }

            Toggle(isOn: $showPinyin) {
                Text("Show Pinyin")
            }
            .padding()

            Button("End Session") {
                presentationMode.wrappedValue.dismiss()
            }
            .padding()
            .foregroundColor(.red)
        }
        .sheet(isPresented: $showingSummary) {
            SessionSummaryView(
                correctAnswers: correctAnswers,
                incorrectAnswers: incorrectAnswers,
                totalCards: flashcards.count
            )
        }
    }
    
    func markAnswer(correct: Bool) {
        if correct {
            correctAnswers += 1
        } else {
            incorrectAnswers += 1
        }
        
        if currentIndex < flashcards.count - 1 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                currentIndex += 1
                isFlipped = false
            }
        } else {
            // --- QUESTA È LA PARTE NUOVA ---
                    // FINE SESSIONE: Calcola e salva il record
                    
                    // Calcola il punteggio da 0 a 100
                    let finalScore = (Double(correctAnswers) / Double(flashcards.count)) * 100.0
                    
                    // Crea il record
                    let record = SessionRecord(
                        date: Date(), // Data e ora attuali
                        score: finalScore,
                        deckName: deckName, // Nome del mazzo
                        correctCount: correctAnswers,
                        totalCount: flashcards.count
                    )
                    
                    // Salva il record usando il nostro store
                    StatisticsStore.shared.addRecord(record)
                    // --- FINE PARTE NUOVA ---
                    
                    // Ora mostra il riepilogo (come prima)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        showingSummary = true
                    }
                }
        
    }
}

// --- MODIFICHE QUI SOTTO ---

struct FlashcardFront: View {
    let character: String
    let pinyin: String
    let showPinyin: Bool
    
    var body: some View {
        VStack(spacing: 15) {
            if showPinyin {
                Text(pinyin)
                    .font(.title)
                    .foregroundColor(.secondary)
            }
            
            Text(character)
                // --- MODIFICA: Dimensione carattere ridotta ---
                .font(.system(size: 45)) // Era 80
            
            Button(action: {
                TextToSpeech.shared.speak(text: character)
            }) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.title)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        // --- MODIFICA: Altezza ridotta ---
        .frame(width: 300, height: 220) // Era 250
        .background(Color.white)
        .cornerRadius(20)
        .shadow(radius: 5)
    }
}

struct FlashcardBack: View {
    let translation: String
    
    var body: some View {
        VStack {
            Text(translation)
                .font(.largeTitle)
                .foregroundColor(.gray)
        }
        .padding()
        // --- MODIFICA: Altezza ridotta ---
        .frame(width: 300, height: 220) // Era 250
        .background(Color.white)
        .cornerRadius(20)
        .shadow(radius: 5)
        .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
    }
}

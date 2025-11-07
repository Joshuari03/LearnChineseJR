import SwiftUI
import UniformTypeIdentifiers

struct DeckDetailView: View {
    @Binding var deck: Deck
    @State private var showingAddCardView = false
    @State private var showingFlashcardView = false
    
    @State private var showingSessionOptions = false
    @State private var cardsForSession: [Flashcard] = []
    
    // Stati per l'esportazione
    @State private var isExporting = false
    @State private var documentToExport: DeckFile?

    var body: some View {
        VStack {
            List {
                // --- MODIFICA PRINCIPALE: Usiamo gli indici per i binding ---
                ForEach(deck.flashcards.indices.reversed(), id: \.self) { index in
                    // Creiamo un link di navigazione per ogni riga
                    NavigationLink(destination: EditCardView(card: $deck.flashcards[index])) {
                        HStack {
                            Text(deck.flashcards[index].character).font(.largeTitle)
                            VStack(alignment: .leading) {
                                Text(deck.flashcards[index].pinyin)
                                Text(deck.flashcards[index].translation).font(.subheadline).foregroundColor(.gray)
                            }
                        }
                    }
                }
                .onDelete(perform: deleteCard)
            }
            
            Button(action: {
                if !deck.flashcards.isEmpty {
                    showingSessionOptions = true
                }
            }) {
                Text("Start Session")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(deck.flashcards.isEmpty ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()
            .disabled(deck.flashcards.isEmpty)
        }
        .navigationTitle(deck.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    exportDeck()
                }) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingAddCardView.toggle()
                }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddCardView) {
            // Nota: AddCardView ora ha bisogno di un @Binding al mazzo intero
            // per la logica anti-duplicati. Dovremo aggiornarla,
            // ma per ora passiamo solo il binding alle flashcards.
            // Aggiorniamo AddCardView per renderlo coerente.
            AddCardView(flashcards: $deck.flashcards)
        }
        .fullScreenCover(isPresented: $showingFlashcardView) {
            FlashcardView(deckName: deck.name, flashcards: cardsForSession)
        }
        .confirmationDialog("Select Session Length", isPresented: $showingSessionOptions, titleVisibility: .visible) {
            Button("100% (All Cards)") { startSession(percentage: 1.0) }
            Button("75% (Newest)") { startSession(percentage: 0.75) }
            Button("50% (Newest)") { startSession(percentage: 0.50) }
            Button("25% (Newest)") { startSession(percentage: 0.25) }
            Button("Cancel", role: .cancel) { }
        }
        .fileExporter(
            isPresented: $isExporting,
            document: documentToExport,
            contentType: .json,
            defaultFilename: "\(deck.name).json"
        ) { result in
            switch result {
            case .success(let url):
                print("Deck saved successfully to \(url)")
            case .failure(let error):
                print("Failed to export deck: \(error.localizedDescription)")
            }
        }
    }
    
    func deleteCard(at offsets: IndexSet) {
        let originalIndices = offsets.map { deck.flashcards.count - 1 - $0 }
        let originalIndexSet = IndexSet(originalIndices)
        deck.flashcards.remove(atOffsets: originalIndexSet)
    }
    
    func startSession(percentage: Double) {
        let totalCount = deck.flashcards.count
        let countToTake = Int(ceil(Double(totalCount) * percentage))
        let sessionCards = Array(deck.flashcards.suffix(countToTake))
        cardsForSession = sessionCards.shuffled()
        showingFlashcardView = true
    }
    
    func exportDeck() {
        self.documentToExport = DeckFile(deck: deck)
        self.isExporting = true
    }
}

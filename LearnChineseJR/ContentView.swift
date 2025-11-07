import SwiftUI
import UniformTypeIdentifiers

// Questa è la nuova vista principale con le schede
struct ContentView: View {
    var body: some View {
        TabView {
            // Scheda 1: I tuoi mazzi (tutta la logica che avevamo prima)
            DeckListView()
                .tabItem {
                    Label("Decks", systemImage: "rectangle.stack")
                }
            
            // Scheda 2: La nuova vista delle statistiche
            StatisticsView()
                .tabItem {
                    Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
                }
        }
    }
}


// --- Abbiamo spostato tutta la vecchia logica di ContentView qui ---
struct DeckListView: View {
    @State private var decks: [Deck] = []
    @State private var showingAddDeckAlert = false
    @State private var newDeckName = ""
    @State private var searchQuery = ""
    
    @State private var isImporting = false
    @State private var importAlertMessage = ""
    @State private var showingImportAlert = false

    var searchResults: [SearchResult] {
        if searchQuery.isEmpty {
            return []
        }
        var results: [SearchResult] = []
        for deck in decks {
            let matchingCards = deck.flashcards.filter { card in
                card.character.localizedCaseInsensitiveContains(searchQuery) ||
                card.pinyin.localizedCaseInsensitiveContains(searchQuery) ||
                card.translation.localizedCaseInsensitiveContains(searchQuery)
            }
            for card in matchingCards {
                results.append(SearchResult(deckName: deck.name, flashcard: card))
            }
        }
        return results
    }

    var body: some View {
        NavigationView {
            VStack {
                if searchQuery.isEmpty {
                    deckListView
                } else {
                    searchResultsListView
                }
            }
            .navigationTitle("My Decks")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        isImporting = true
                    }) {
                        Image("square.and.arrow.down")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        newDeckName = ""
                        showingAddDeckAlert.toggle()
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .onAppear(perform: loadDecks)
            .alert("New Deck", isPresented: $showingAddDeckAlert) {
                TextField("Deck Name (e.g., HSK 1)", text: $newDeckName)
                Button("Create", action: addDeck)
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Please enter a name for your new deck.")
            }
            .onChange(of: decks) {
                saveDecks()
            }
            .searchable(text: $searchQuery, prompt: "Search cards (character, pinyin, translation)")
            .autocapitalization(.none)
            .fileImporter(
                isPresented: $isImporting,
                allowedContentTypes: [.json],
                onCompletion: handleImport
            )
            .alert("Import Result", isPresented: $showingImportAlert) {
                Button("OK") { }
            } message: {
                Text(importAlertMessage)
            }
        }
    }
    
    var deckListView: some View {
        Group {
            if decks.isEmpty {
                Text("No decks found. Tap '+' to create your first deck!")
                    .font(.headline)
                    .foregroundColor(.gray)
            } else {
                List {
                    ForEach(decks) { deck in
                        NavigationLink(destination: DeckDetailView(deck: binding(for: deck))) {
                            VStack(alignment: .leading) {
                                Text(deck.name).font(.headline)
                                Text("\(deck.flashcards.count) cards")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteDeck)
                }
            }
        }
    }
    
    var searchResultsListView: some View {
        List(searchResults) { result in
            HStack {
                Text(result.flashcard.character).font(.title)
                VStack(alignment: .leading) {
                    Text(result.flashcard.pinyin)
                    Text(result.flashcard.translation).font(.subheadline)
                }
                Spacer()
                Text(result.deckName)
                    .font(.caption)
                    .padding(5)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(5)
            }
        }
    }

    private func binding(for deck: Deck) -> Binding<Deck> {
        guard let deckIndex = decks.firstIndex(where: { $0.id == deck.id }) else {
            fatalError("Can't find deck in array")
        }
        return $decks[deckIndex]
    }
    
    private func handleImport(result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.startAccessingSecurityScopedResource() else {
                importAlertMessage = "Error: Could not access the file."
                showingImportAlert = true
                return
            }
            
            do {
                let data = try Data(contentsOf: url)
                var importedDeck = try JSONDecoder().decode(Deck.self, from: data)
                url.stopAccessingSecurityScopedResource()
                
                importedDeck.id = UUID()
                
                if decks.contains(where: { $0.name == importedDeck.name }) {
                    importedDeck.name = "\(importedDeck.name) (Imported)"
                }
                
                decks.append(importedDeck)
                importAlertMessage = "Deck '\(importedDeck.name)' imported successfully!"
                
            } catch {
                url.stopAccessingSecurityScopedResource()
                importAlertMessage = "Import Failed: The file seems to be corrupted or not a valid deck file. \(error.localizedDescription)"
            }
            
        case .failure(let error):
            importAlertMessage = "Import Failed: \(error.localizedDescription)"
        }
        
        showingImportAlert = true
    }
    
    func addDeck() {
        guard !newDeckName.isEmpty else { return }
        let newDeck = Deck(name: newDeckName, flashcards: [])
        decks.append(newDeck)
    }

    func deleteDeck(at offsets: IndexSet) {
        decks.remove(atOffsets: offsets)
    }
    
    func saveDecks() {
        if let encoded = try? JSONEncoder().encode(decks) {
            UserDefaults.standard.set(encoded, forKey: "decks")
        }
    }

    func loadDecks() {
        if let data = UserDefaults.standard.data(forKey: "decks") {
            if let decodedDecks = try? JSONDecoder().decode([Deck].self, from: data) {
                self.decks = decodedDecks
                return
            }
        }
        self.decks = []
    }
}

// Questa è necessaria per la ricerca
struct SearchResult: Identifiable {
    var id = UUID()
    let deckName: String
    let flashcard: Flashcard
}


import SwiftUI

struct AddCardView: View {
    @Environment(\.presentationMode) var presentationMode
    @Binding var flashcards: [Flashcard]
    
    @State private var character = ""
    @State private var generatedPinyin = ""
    @State private var translation = ""
    
    // --- NUOVO: Stato per l'avviso di duplicato ---
    @State private var showingDuplicateAlert = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Chinese")) {
                    TextField("Character (e.g., 你好)", text: $character)
                    
                    if !generatedPinyin.isEmpty {
                        HStack {
                            Text("Pinyin:")
                            Text(generatedPinyin)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("Translation")) {
                    TextField("Your language (e.g., Ciao)", text: $translation)
                }
            }
            .navigationTitle("Add New Card")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        // --- NUOVA LOGICA DI SALVATAGGIO ---
                        saveCard()
                    }
                    // Il pulsante Salva si attiva solo se i campi (puliti) non sono vuoti
                    .disabled(character.trimmingCharacters(in: .whitespaces).isEmpty ||
                              translation.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onChange(of: character) {
                generatedPinyin = character.toPinyin()
            }
            // --- NUOVO: Avviso di duplicato ---
            .alert("Duplicate Card", isPresented: $showingDuplicateAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("A card with this character already exists in this deck.")
            }
        }
    }
    
    // --- NUOVA FUNZIONE: Logica di salvataggio ---
    func saveCard() {
        // Pulisci l'input da spazi bianchi
        let newCharacter = character.trimmingCharacters(in: .whitespaces)
        let newTranslation = translation.trimmingCharacters(in: .whitespaces)
        
        // Rigenera il Pinyin basato sul carattere pulito
        let newPinyin = newCharacter.toPinyin()
        
        // Controllo duplicati (confronta solo il carattere pulito)
        if flashcards.contains(where: { $0.character == newCharacter }) {
            // Se è un duplicato, mostra l'avviso
            showingDuplicateAlert = true
        } else {
            // Altrimenti, crea la carta e chiudi la vista
            let newFlashcard = Flashcard(character: newCharacter, pinyin: newPinyin, translation: newTranslation)
            flashcards.append(newFlashcard)
            presentationMode.wrappedValue.dismiss()
        }
    }
}

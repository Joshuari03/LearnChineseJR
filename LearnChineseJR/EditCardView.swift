import SwiftUI

struct EditCardView: View {
    @Binding var card: Flashcard
    @Environment(\.presentationMode) var presentationMode
    
    // Stati locali per contenere le modifiche
    @State private var character: String
    @State private var pinyin: String
    @State private var translation: String
    
    // Inizializzatore per impostare gli stati dal binding
    init(card: Binding<Flashcard>) {
        _card = card
        _character = State(initialValue: card.wrappedValue.character)
        _pinyin = State(initialValue: card.wrappedValue.pinyin)
        _translation = State(initialValue: card.wrappedValue.translation)
    }

    var body: some View {
        // Usiamo Form invece di NavigationView perché è già in una stack di navigazione
        Form {
            Section(header: Text("Chinese")) {
                TextField("Character", text: $character)
                
                HStack {
                    Text("Pinyin:")
                    Text(pinyin)
                        .foregroundColor(.secondary)
                }
            }
            
            Section(header: Text("Translation")) {
                TextField("Translation", text: $translation)
            }
        }
        .navigationTitle("Edit Card")
        .navigationBarTitleDisplayMode(.inline) // Sta meglio
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveChanges()
                }
                .disabled(character.trimmingCharacters(in: .whitespaces).isEmpty ||
                          translation.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onChange(of: character) {
            // Aggiorna automaticamente il pinyin se il carattere cambia
            pinyin = character.toPinyin()
        }
    }
    
    func saveChanges() {
        // Pulisci l'input
        let cleanedCharacter = character.trimmingCharacters(in: .whitespaces)
        let cleanedTranslation = translation.trimmingCharacters(in: .whitespaces)
        let cleanedPinyin = cleanedCharacter.toPinyin()
        
        // Salva le modifiche direttamente nel binding
        card.character = cleanedCharacter
        card.pinyin = cleanedPinyin
        card.translation = cleanedTranslation
        
        presentationMode.wrappedValue.dismiss()
    }
}

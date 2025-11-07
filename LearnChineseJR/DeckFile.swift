import SwiftUI
import UniformTypeIdentifiers // Importante per definire il tipo di file

struct DeckFile: FileDocument {
    // Dice a SwiftUI che stiamo lavorando con file JSON
    static var readableContentTypes: [UTType] = [.json]
    static var writableContentTypes: [UTType] = [.json]

    // Il mazzo che vogliamo esportare
    var deck: Deck

    // Inizializzatore per creare il documento dal nostro mazzo
    init(deck: Deck) {
        self.deck = deck
    }

    // Questa funzione viene chiamata quando l'utente tenta di IMPORTARE (per il futuro)
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        
        let decoder = JSONDecoder()
        self.deck = try decoder.decode(Deck.self, from: data)
    }

    // Questa funzione viene chiamata quando l'utente ESPORTA
    // Converte il nostro mazzo in dati JSON
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted // Rende il JSON leggibile
        
        let data = try encoder.encode(self.deck)
        return FileWrapper(regularFileWithContents: data)
    }
}

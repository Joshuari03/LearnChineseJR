import Foundation

// Definisce la struttura di un singolo record di sessione di studio
struct SessionRecord: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date // Data e ora di fine sessione
    var score: Double // Il punteggio da 0 a 100
    var deckName: String // Il nome del mazzo studiato
    var correctCount: Int // Quanti corretti
    var totalCount: Int // Totale carte
}

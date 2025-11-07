import Foundation

// Aggiungiamo solo Equatable qui. Il resto era già corretto.
struct Flashcard: Identifiable, Codable, Equatable {
    var id = UUID()
    var character: String
    var pinyin: String
    var translation: String
}

//
//  Deck.swift
//  LearnChineseJR
//
//  Created by Joshua Rizzello on 02/09/25.
//

import Foundation

// Abbiamo rimosso la struct Flashcard duplicata da questo file.
// Abbiamo anche rimosso la funzione '==' perché Swift la crea da solo.
struct Deck: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var flashcards: [Flashcard]
}

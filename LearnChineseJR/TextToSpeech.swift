import Foundation
import AVFoundation

class TextToSpeech {
    static let shared = TextToSpeech()
    private let synthesizer = AVSpeechSynthesizer()

    func speak(text: String, language: String = "zh-CN") {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        
        synthesizer.speak(utterance)
    }
}

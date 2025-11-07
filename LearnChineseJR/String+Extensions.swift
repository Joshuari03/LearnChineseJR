import Foundation

extension String {
    /// Converte una stringa di caratteri cinesi nel suo corrispondente Pinyin con i toni.
    /// Esempio: "你好" -> "nǐ hǎo"
    func toPinyin() -> String {
        let mutableString = NSMutableString(string: self)
        CFStringTransform(mutableString, nil, kCFStringTransformMandarinLatin, false)
        return String(mutableString)
    }
}

import Foundation
import NaturalLanguage

/// The language a piece of text is written in, for reading it aloud in a voice that speaks it.
public enum SpokenLanguage {
    /// The ISO 639-1 code of the language most of `text` is in, such as "ja"; nil when it cannot tell.
    public static func code(of text: String) -> String? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        guard let language = recognizer.dominantLanguage, language != .undetermined else { return nil }
        // "zh-Hans" and "zh-Hant" are both read by a Chinese voice.
        return language.rawValue.split(separator: "-").first.map(String.init)
    }

    /// The name of the language with code `code`, as `interface` writes it, such as "日语" or "Japanese".
    public static func name(of code: String, in interface: AppLanguage) -> String {
        if let known = AppLanguage.allCases.first(where: { $0.code == code }), known == interface { return known.nativeName }
        let locale = Locale(identifier: interface.code)
        guard let name = locale.localizedString(forLanguageCode: code) else { return code }
        return name.prefix(1).uppercased(with: locale) + name.dropFirst()
    }

    /// A sentence to try a voice of `code` on for `speech`: the app's sample saying what the voice
    /// reads where the app speaks the language, or else the language's own name for itself.
    public static func sample(in code: String, for speech: SpeechKind) -> String {
        if let known = AppLanguage.allCases.first(where: { $0.code == code }) { return AppStrings(language: known).speechSample(speech) }
        return Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
    }
}

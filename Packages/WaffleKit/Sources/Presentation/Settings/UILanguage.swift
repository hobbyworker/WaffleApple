//
//  UILanguage.swift
//  WaffleKit — Presentation / Settings
//
//  The languages Settings ▸ UI offers, and the choice to follow the system's.
//

public enum UILanguage {
    /// The picker's choice for following the system's language.
    public static let system = "system"

    /// The languages offered, in the picker's order — the screens name each in its own script.
    /// ⚠️ Must match the bundled localizations, or the picker offers a language that falls back
    /// to English.
    public static let codes: [String] = [
        "en",
        "ko",
        "ja",
        "zh-Hans",
        "zh-Hant",
        "es",
        "es-419",
        "pt-PT",
        "pt-BR",
        "fr",
        "de",
        "it",
        "nl",
        "pl",
        "ru",
        "sv",
        "tr",
        "id",
        "vi",
        "th",
        "hi",
        "ar",
    ]
}

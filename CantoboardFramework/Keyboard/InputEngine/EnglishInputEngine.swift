//
//  EnglishInputEngine.swift
//  KeyboardKit
//
//  Created by Alex Man on 1/20/21.
//

import Foundation
import UIKit

import CocoaLumberjackSwift

class InputTextBuffer {
    private(set) var _text: String
    private(set) var caretIndex: String.Index
    
    init() {
        _text = ""
        caretIndex = _text.endIndex
    }
    
    func insert(char: Character) {
        _text.insert(char, at: caretIndex)
        guard caretIndex != _text.endIndex else { return }
        caretIndex = _text.index(after: caretIndex)
        
        textOverride = nil
    }
        
    func moveCaret(offset: Int) -> Bool {
        guard abs(offset) == 1 else {
            DDLogInfo("moveCaret offset \(offset) not supproted.")
            return false
        }
        
        let isMovingLeft = offset < 0
        if isMovingLeft {
            guard caretIndex != _text.startIndex else { return false }
            caretIndex = _text.index(before: caretIndex)
            return true
        } else {
            guard caretIndex != _text.endIndex else { return false }
            caretIndex = _text.index(after: caretIndex)
            return true
        }
    }
    
    func setCaret(position: Int) -> Bool {
        guard 0 <= position && position <= _text.count else {
            DDLogInfo("setCaret position \(position) is OOB. Text length: \(_text.count)")
            return false
        }
        
        caretIndex = _text.index(_text.startIndex, offsetBy: position)
        return true
    }
    
    func clear() {
        _text = ""
        caretIndex = _text.endIndex
        textOverride = nil
    }
    
    func backspace() -> Bool {
        guard caretIndex != _text.startIndex else { return false }
        let orgCaretIndex = caretIndex
        _ = moveCaret(offset: -1)
        _text.remove(at: _text.index(before: orgCaretIndex))
        textOverride = nil
        return true
    }
    
    var caretPosition: Int {
        get {
            _text.distance(from: _text.startIndex, to: caretIndex)
        }
    }
    
    var textOverride: String?
    
    var text: String {
        textOverride ?? _text
    }
}

class EnglishInputEngine: InputEngine {
    static var language = Settings.cached.englishLocale.rawValue {
        didSet {
            englishDictionary = DefaultDictionary(locale: language)
            dictionaryLookupCache.removeAll()
        }
    }
    static var userDictionary = UserDictionary()
    
    private static let highFreqSuffixes = ["’m", "’t", "’d", "’s", "’ve", "’re", "’ll"]
    private static let commonContractionPrefixes = ["i", "we", "you", "he", "she", "it", "they", "can", "would", "could"]
    private static let textChecker = UITextChecker()
    private(set) static var englishDictionary = DefaultDictionary(locale: language)
    
    // Cache for dictionary lookups to avoid repeated lookups for the same prefix
    private static var dictionaryLookupCache: [String: Set<String>] = [:]
    private static let maxCacheSize = 50
    
    static func invalidateDictionaryLookupCache(for word: String) {
        dictionaryLookupCache.removeValue(forKey: word.lowercased())
    }
    
    private var inputTextBuffer = InputTextBuffer()
    var textBeforeInput, textAfterInput: String?
    // HACK FIXME Remove this. We should not override the text for auto correction. But to show and preselect the auto correct candidate.
    var disableTextOverride = false
    
    private(set) var candidates: [String] = []
    private(set) var isWord: Bool = false
    private(set) var prefectCandidatesStartIndex = 0, worstCandidatesStartIndex = 0
    
    init() {
        _ = Self.englishDictionary
    }
    
    func processChar(_ char: Character) -> Bool {
        if char.isASCII {
            inputTextBuffer.insert(char: char)
            updateCandidates()
            return true
        }
        return false
    }
    
    func moveCaret(offset: Int) -> Bool {
        _ = inputTextBuffer.moveCaret(offset: offset)
        return false
    }
    
    func setCaret(position: Int) -> Bool {
        _ = inputTextBuffer.setCaret(position: position)
        return false
    }
    
    func clearInput() {
        inputTextBuffer.clear()
        updateCandidates()
    }
    
    func processBackspace() -> Bool {
        if inputTextBuffer.backspace() {
            updateCandidates()
            return true
        }
        return false
    }
    
    private func lookupInDictionary(wordLowercased: String) -> Set<String> {
        // Check cache first
        if let cached = Self.dictionaryLookupCache[wordLowercased] {
            return cached
        }
        
        let englishDictionary = Self.englishDictionary
        let userDictionary = Self.userDictionary
        
        let defaultEnglishDictionaryWords = englishDictionary.getWords(wordLowercased: wordLowercased)
        let userDictionaryWords = userDictionary.getWords(wordLowercased: wordLowercased)
        let englishDictionaryWords = defaultEnglishDictionaryWords + userDictionaryWords
        let englishDictionaryWordsSet = englishDictionaryWords.mapToSet({ $0 })
        
        // Cache the result (with size limit)
        if Self.dictionaryLookupCache.count >= Self.maxCacheSize {
            // Simple eviction: remove a random entry
            if let firstKey = Self.dictionaryLookupCache.keys.first {
                Self.dictionaryLookupCache.removeValue(forKey: firstKey)
            }
        }
        Self.dictionaryLookupCache[wordLowercased] = englishDictionaryWordsSet
        
        return englishDictionaryWordsSet
    }
    
    func updateCandidates() {
        var text = inputTextBuffer.text, textLowercased = text.lowercased()
        guard !text.isEmpty && text.count < 25 else {
            isWord = false
            candidates = [text]
            prefectCandidatesStartIndex = 0
            worstCandidatesStartIndex = 0
            return
        }
        
        let combined = (textBeforeInput ?? "") + text
        let wordRange = combined.index(combined.endIndex, offsetBy: -text.count)..<combined.endIndex
        let nsWordRange = NSRange(wordRange, in: combined)
        
        let textChecker = Self.textChecker
        
        let isInAppleDictionary = textChecker.rangeOfMisspelledWord(in: combined, range: nsWordRange, startingAt: 0, wrap: false, language: Self.language).location == NSNotFound
        let englishDictionaryWordsSet = lookupInDictionary(wordLowercased: textLowercased)
        var candidateSets = Set<String>()
        
        isWord = (!englishDictionaryWordsSet.isEmpty || text.allSatisfy({ $0.isUppercase }))
        
        candidates = []
        var worstCandidates:[String] = []
        prefectCandidatesStartIndex = 0
        worstCandidatesStartIndex = 0
        
        if Settings.cached.enableSystemLexicon,
           let systemLexicon = SessionState.systemLexicon {
            let lexiconCandidates = systemLexicon.entries.filter({
                let input = text.lowercased()
                let userInput = $0.userInput.lowercased()
                return input.count >= 3 && userInput.hasPrefix(input) || input == userInput
            }).map { $0.documentText }
            for lexiconCandidate in lexiconCandidates {
                candidates.append(lexiconCandidate)
                candidateSets.insert(lexiconCandidate)
            }
        }
        
        let spellCorrectionCandidates = textChecker.guesses(forWordRange: nsWordRange, in: combined, language: Self.language) ?? []
        
        var performCaseCorrection = false
        
        if !disableTextOverride && text == "i" && textBeforeInput?.hasSuffix(" ") ?? true && textAfterInput?.hasPrefix(" ") ?? true {
            inputTextBuffer.textOverride = "I"
            candidates.append("i")
            prefectCandidatesStartIndex += 1
            performCaseCorrection = true
        }
        
        if !disableTextOverride,
           let firstCaseCorrectedCandidate = spellCorrectionCandidates.prefix(7).first(where: { $0.lowercased() == textLowercased && $0.caseChangeCount() <= 1 }) {
            if isInAppleDictionary {
                text = firstCaseCorrectedCandidate
            } else {
                inputTextBuffer.textOverride = firstCaseCorrectedCandidate
            }
            performCaseCorrection = true
        }
        
        let isContraction = Self.commonContractionPrefixes.contains(where: { textLowercased.starts(with: $0) && textLowercased.count != $0.count })
        if performCaseCorrection && !isContraction {
            candidates.append(text)
            prefectCandidatesStartIndex += 1
            worstCandidatesStartIndex = candidates.count
            isWord = true
            return
        }
        
        // If the user is typing a word after an English word, run autocomplete.
        let autoCompleteCandidates: [String]
        if textBeforeInput?.suffix(2).first?.isEnglishLetter ?? false {
            autoCompleteCandidates = textChecker.completions(forPartialWordRange: nsWordRange, in: combined, language: Self.language) ?? []
        } else {
            autoCompleteCandidates = []
        }
        
        let textStartsUppercase = text.first?.isUppercase ?? false
        englishDictionaryWordsSet.forEach({ word in
            var word = word
            if textStartsUppercase && word.first?.isLowercase == true && word.allSatisfy({ $0.isLowercase }) {
                word = word.capitalized
            }
            if candidateSets.contains(word) { return }
            if word == text {
                candidates.insert(word, at: 0)
            } else {
                candidates.append(word)
            }
            candidateSets.insert(word)
            prefectCandidatesStartIndex += 1
        })
        
        // If the dictionary doesn't contain the input word, but iOS considers it as a word, demote it.
        if isInAppleDictionary && !isWord && !candidateSets.contains(text) {
            worstCandidates.append(text)
            candidateSets.insert(text)
        }
        
        for originalWord in spellCorrectionCandidates + autoCompleteCandidates {
            let word = originalWord.replacingOccurrences(of: "\'", with: "’") // Replace single quote with opening single quote to match iOS default.
            let wordLowercased = word.lowercased()
            if word.isEmpty || word == text || candidateSets.contains(word) {
                continue // We added the word already. Ignore.
            } else if Self.highFreqSuffixes.contains(where: { wordLowercased.hasSuffix($0) }) && word.filter({ $0.isEnglishLetter }).caseInsensitiveCompare(text) == .orderedSame {
                // Special case for correcting patterns like cant -> can't. lets -> let's.
                candidates.insert(word, at: 0)
                candidateSets.insert(word)
                prefectCandidatesStartIndex += 1
                isWord = true
            } else if word.contains(where: { $0 == " " || $0 == "-" }) {
                worstCandidates.append(word)
                candidateSets.insert(word)
            } else {
                let caseCorrectedCandidate = textStartsUppercase && word.first?.isLowercase == true ? word.capitalized : word
                if candidateSets.contains(caseCorrectedCandidate) { continue }
                if !lookupInDictionary(wordLowercased: word.lowercased()).isEmpty {
                    candidates.append(caseCorrectedCandidate)
                } else {
                    worstCandidates.append(caseCorrectedCandidate)
                }
                candidateSets.insert(caseCorrectedCandidate)
            }
        }
        
        worstCandidatesStartIndex = candidates.count
        candidates.append(contentsOf: worstCandidates)
        
        // DDLogInfo("English candidates \(candidates)")
    }
    
    func selectCandidate(_ index: Int) -> String? {
        return candidates[safe: index]
    }
    
    var composition: Composition? {
        get {
            return Composition(text: inputTextBuffer.text, caretIndex: inputTextBuffer.caretPosition)
        }
    }
}

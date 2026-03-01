import Foundation

enum SpeciesNameResolver {
    static func displayName(
        for speciesId: String,
        nickname: String? = nil,
        individualName: String? = nil
    ) -> String {
        if let nickname {
            let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                return trimmed
            }
        }

        if let species = SpeciesRegistry.shared.species(byId: speciesId) {
            return species.name
        }

        // Hybrid IDs should always use synthetic naming, not fallback concatenation.
        if let components = parseHybridComponents(speciesId), components.count >= 2 {
            var result = displayName(for: components[0], nickname: nil, individualName: nil)
            for idx in 1..<components.count {
                let other = displayName(for: components[idx], nickname: nil, individualName: nil)
                result = blendedHybridName(nameA: result, nameB: other)
            }
            return result
        }

        if let individualName {
            let trimmed = individualName.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                return trimmed
            }
        }

        guard parseHybridComponents(speciesId) == nil else {
            return speciesId
        }
        return speciesId
    }

    static func displayName(for animal: Animal) -> String {
        displayName(
            for: animal.speciesId,
            nickname: animal.nickname,
            individualName: animal.name
        )
    }

    private static func parseHybridComponents(_ speciesId: String) -> [String]? {
        guard speciesId.hasPrefix("H_") else { return nil }
        let parts = String(speciesId.dropFirst(2)).split(separator: "_").map(String.init)
        return parts.count >= 2 ? parts : nil
    }

    private static func blendedHybridName(nameA: String, nameB: String) -> String {
        if let hangulBlend = blendedHangulHybridName(nameA: nameA, nameB: nameB) {
            return hangulBlend
        }

        let a = normalizedNameToken(nameA)
        let b = normalizedNameToken(nameB)
        guard !a.isEmpty, !b.isEmpty else { return nameA + nameB }

        var stemA = leadingStem(from: a)
        var chunkB = leadingPronounceableChunk(from: b)

        if let last = stemA.last, let first = chunkB.first, last == first {
            chunkB = String(chunkB.dropFirst())
        }
        if let last = stemA.last, let first = chunkB.first, isVowel(last), isVowel(first) {
            chunkB = String(chunkB.dropFirst())
        }

        var merged = stemA + chunkB
        if merged.count < 4 {
            merged = a + String(b.prefix(2))
        }
        return merged.prefix(1).uppercased() + merged.dropFirst()
    }

    /// For Korean names, blend one syllable at a time from each parent, 50/50 contribution.
    /// Example: "늑대" + "뱀" -> "늑뱀", "호랑이" + "여우" -> "호여랑우"
    private static func blendedHangulHybridName(nameA: String, nameB: String) -> String? {
        let a = hangulSyllables(from: nameA)
        let b = hangulSyllables(from: nameB)
        guard !a.isEmpty, !b.isEmpty else { return nil }

        let targetA = max(1, Int(ceil(Double(a.count) / 2.0)))
        let targetB = max(1, Int(ceil(Double(b.count) / 2.0)))

        var ai = 0
        var bi = 0
        var useA = true
        var out: [Character] = []

        while ai < targetA || bi < targetB {
            if useA {
                if ai < targetA, ai < a.count {
                    out.append(a[ai])
                    ai += 1
                } else if bi < targetB, bi < b.count {
                    out.append(b[bi])
                    bi += 1
                }
            } else {
                if bi < targetB, bi < b.count {
                    out.append(b[bi])
                    bi += 1
                } else if ai < targetA, ai < a.count {
                    out.append(a[ai])
                    ai += 1
                }
            }
            useA.toggle()
        }

        return String(out)
    }

    private static func hangulSyllables(from raw: String) -> [Character] {
        raw.filter { isHangulSyllable($0) }
    }

    private static func isHangulSyllable(_ c: Character) -> Bool {
        guard let scalar = c.unicodeScalars.first, c.unicodeScalars.count == 1 else { return false }
        return scalar.value >= 0xAC00 && scalar.value <= 0xD7A3
    }

    private static func normalizedNameToken(_ raw: String) -> String {
        raw.lowercased().filter { $0.isLetter }
    }

    private static func trimWeakTail(_ token: String) -> String {
        let suffixes = ["en", "on", "er", "or", "ie", "y", "e"]
        for suffix in suffixes where token.count > 3 && token.hasSuffix(suffix) {
            return String(token.dropLast(suffix.count))
        }
        return token
    }

    private static func leadingStem(from token: String) -> String {
        if token.count <= 4 { return token }
        let length = max(3, Int(ceil(Double(token.count) * 0.7)))
        return trimWeakTail(String(token.prefix(length)))
    }

    private static func leadingPronounceableChunk(from token: String) -> String {
        if token.count <= 3 { return token }
        let chars = Array(token)
        if chars.count >= 3, !isVowel(chars[0]), isVowel(chars[1]), !isVowel(chars[2]) {
            return String(chars.prefix(3))
        }
        if chars.count >= 2, !isVowel(chars[0]), isVowel(chars[1]) {
            return String(chars.prefix(2))
        }
        return String(chars.prefix(3))
    }

    private static func isVowel(_ c: Character) -> Bool {
        "aeiou".contains(c)
    }
}

//
//  MoonHealthCardSelector.swift
//  Vrata
//
//  Pure selection logic for surfacing MoonHealthCards
//  based on the current tithi and paksha.
//

import Foundation

struct MoonHealthCardSelector {

    /// Returns up to 2 cards relevant to the current lunar day.
    ///
    /// - Parameters:
    ///   - tithi: The current tithi number (1–30).
    ///   - paksha: The current paksha tag (.shukla or .krishna).
    /// - Returns: An array of at most 2 `MoonHealthCard` values.
    static func cards(for tithi: Int, paksha: PakshaTag) -> [MoonHealthCard] {
        let all = MoonHealthCard.all

        // 1. Ekadashi — tithi 11 (Shukla) or 26 (Krishna)
        if tithi == 11 || tithi == 26 {
            if let card = all.first(where: { $0.id == 8 }) {
                return [card]
            }
        }

        // 2. Purnima — tithi 15
        if tithi == 15 {
            let ids = [4, 11, 13]
            let matched = all.filter { ids.contains($0.id) }
            return Array(matched.prefix(2))
        }

        // 3. Amavasya — tithi 30 or 1
        if tithi == 30 || tithi == 1 {
            let ids = [9, 15]
            let matched = all.filter { ids.contains($0.id) }
            return Array(matched.prefix(2))
        }

        // 4. General — filter by paksha match, prioritize triggerTithi hits
        let eligible = all.filter { card in
            card.pakshaTag == paksha || card.pakshaTag == .any
        }

        let withTrigger = eligible.filter { card in
            guard let triggers = card.triggerTithi else { return false }
            return triggers.contains(tithi)
        }

        let withoutTrigger = eligible.filter { card in
            card.triggerTithi == nil || !card.triggerTithi!.contains(tithi)
        }

        let combined = withTrigger + withoutTrigger
        return Array(combined.prefix(2))
    }
}

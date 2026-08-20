import SwiftUI

struct FastingType: Identifiable, Hashable {
    let id: String
    let name: String
    let hindiName: String
    let description: String
    let durationHours: Int
    let color: Color
    let icon: String
    let rules: String
    
    static let allTypes: [FastingType] = [
        FastingType(
            id: "ekadashi",
            name: "Ekadashi",
            hindiName: "एकादशी",
            description: "Lunar day 11 — Agni weakens and Ama builds. Charaka's grain-free fast to reset digestion twice monthly.",
            durationHours: 26,
            color: AppColors.ekadashi,
            icon: "moon.haze",
            rules: "No grains (rice, wheat, corn, barley), legumes, onion, garlic, or regular salt. Permitted: all fruits, dairy, nuts, seeds, sabudana (tapioca), amaranth, sweet potato, makhana, sendha namak. Break fast on Dvadashi morning with tulsi water, then light fruit before the first grain meal."
        ),
        FastingType(
            id: "purnima",
            name: "Purnima",
            hindiName: "पूर्णिमा",
            description: "Full Moon peaks Pitta — cooling fast sunrise to moonrise balances the heightened lunar energy.",
            durationHours: 25,
            color: AppColors.purnima,
            icon: "moon.circle",
            rules: "Fast sunrise to moonrise. Cooling foods only: kheer, yogurt, coconut water, pomegranate, cucumber, fennel, rose preparations. Avoid all spicy, sour, fermented, or heating foods. Moonbathing after moonrise is traditional (Sharad Purnima protocol)."
        ),
        FastingType(
            id: "amavasya",
            name: "Amavasya",
            hindiName: "अमावस्या",
            description: "New Moon — Prana at minimum, body turns inward for repair. Warm liquids and light khichdi; ancestral reverence.",
            durationHours: 9,
            color: AppColors.amavasya,
            icon: "moon",
            rules: "Water, warm herbal teas (ginger, tulsi, chamomile), or vegetable broth until Shradh timing. If eating: plain khichdi (rice and mung dal with ghee and cumin) only. No cold foods, raw salads, or heavy proteins. Pitru Tarpana (ancestral water offering) in the evening."
        ),
        FastingType(
            id: "pradosh",
            name: "Pradosh Vrat",
            hindiName: "प्रदोष व्रत",
            description: "13th lunar day fast dedicated to Lord Shiva",
            durationHours: 14,
            color: AppColors.pradosh,
            icon: "sparkles",
            rules: "Fast from sunrise to moonrise. Fruits, milk, and root vegetables allowed."
        ),
        FastingType(
            id: "somvar",
            name: "Somvar Vrat",
            hindiName: "सोमवार व्रत",
            description: "Monday fast dedicated to Lord Shiva",
            durationHours: 16,
            color: AppColors.somvar,
            icon: "drop",
            rules: "Single meal after sunset. Fruits, milk and light foods during the day."
        ),
        FastingType(
            id: "satyanarayan",
            name: "Satyanarayan",
            hindiName: "सत्यनारायण",
            description: "Vishnu devotional fast with Sattvic diet",
            durationHours: 12,
            color: AppColors.satyanarayan,
            icon: "sun.max",
            rules: "Sattvic vegetarian meal only. No onion, garlic. Prasad after puja."
        )
    ]
}

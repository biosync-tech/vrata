import Foundation

// MARK: - Food Item Model

struct FoodItem: Identifiable {
    let id = UUID()
    let name: String
    let hindiName: String
    let category: String
    let icon: String
    let note: String
}

// MARK: - Observance Food Set
/// Associates a set of allowed and prohibited foods with a specific
/// fasting observance (keyed by fastingType or festival identifier).
/// This model is extensible — new observances can be added by appending
/// to ObservanceFoodData.allObservances.

struct ObservanceFoodSet: Identifiable {
    let id: String                    // Matches fastingType or festival key
    let observanceName: String
    let hindiName: String
    let dietarySummary: String        // One-line rule summary
    let allowed: [FoodItem]
    let prohibited: [FoodItem]
}

// MARK: - Grocery Data (Structured, Extensible)

enum GroceryData {

    // MARK: - Lookup by fasting type or festival key

    /// Returns the food set for a given fasting type identifier (e.g., "ekadashi",
    /// "purnima", "navratri", "pradosh", etc.). Falls back to general sattvic guidance.
    static func foodSet(forFastingType type: String?) -> ObservanceFoodSet {
        guard let type = type else { return regularDay }
        return allObservances[type] ?? regularDay
    }

    /// All observance food sets keyed by identifier.
    static let allObservances: [String: ObservanceFoodSet] = {
        var dict: [String: ObservanceFoodSet] = [:]
        for set in observanceList {
            dict[set.id] = set
        }
        return dict
    }()

    // MARK: - Regular Day (default)

    static let regularDay = ObservanceFoodSet(
        id: "regular",
        observanceName: "Regular Day - Sattvic Guidance",
        hindiName: "सात्विक आहार",
        dietarySummary: "No fasting required. Maintain a balanced Sattvic diet.",
        allowed: [
            FoodItem(name: "All Vegetables", hindiName: "सब्ज़ियाँ", category: "Vegetable", icon: "leaf", note: "Fresh & seasonal"),
            FoodItem(name: "All Grains", hindiName: "अनाज", category: "Grain", icon: "wheat", note: "Whole grains preferred"),
            FoodItem(name: "All Lentils & Beans", hindiName: "दालें", category: "Legume", icon: "circle.grid.3x3", note: "Good protein source"),
            FoodItem(name: "Dairy Products", hindiName: "दूध उत्पाद", category: "Dairy", icon: "cup.and.saucer", note: "Milk, curd, paneer"),
            FoodItem(name: "Fruits & Nuts", hindiName: "फल और मेवे", category: "Fruit", icon: "leaf.fill", note: "Seasonal variety"),
            FoodItem(name: "Ghee & Healthy Oils", hindiName: "घी और तेल", category: "Fat", icon: "drop", note: "Cold-pressed preferred"),
            FoodItem(name: "Natural Sweeteners", hindiName: "प्राकृतिक मिठास", category: "Sweetener", icon: "leaf.arrow.circlepath", note: "Jaggery, honey, sugar"),
            FoodItem(name: "Spices & Herbs", hindiName: "मसाले", category: "Spice", icon: "flame", note: "Turmeric, cumin, coriander")
        ],
        prohibited: [
            FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Rajasic & Tamasic foods"),
            FoodItem(name: "Meat & Eggs", hindiName: "माँस और अंडे", category: "Non-Veg", icon: "xmark.circle", note: "All non-vegetarian items"),
            FoodItem(name: "Alcohol & Tobacco", hindiName: "शराब और तंबाकू", category: "Intoxicant", icon: "xmark.circle", note: "All intoxicants avoided")
        ]
    )

    // MARK: - All Observance Food Sets

    static let observanceList: [ObservanceFoodSet] = [

        // ── Ekadashi ──────────────────────────────────────────
        ObservanceFoodSet(
            id: "ekadashi",
            observanceName: "Ekadashi",
            hindiName: "एकादशी",
            dietarySummary: "Grain-free fast. Fruits, roots, dairy, and sendha namak only.",
            allowed: [
                FoodItem(name: "Sabudana (Tapioca)", hindiName: "साबूदाना", category: "Grain Alternative", icon: "circle.grid.3x3", note: "Soaked overnight, fried or as khichdi"),
                FoodItem(name: "Kuttu Atta (Buckwheat)", hindiName: "कुट्टू का आटा", category: "Grain Alternative", icon: "wheat", note: "Puris, rotis, or pakoras"),
                FoodItem(name: "Singhara Atta (Water Chestnut)", hindiName: "सिंघाड़ा आटा", category: "Grain Alternative", icon: "wheat", note: "Halwa or puris"),
                FoodItem(name: "Rajgira Atta (Amaranth)", hindiName: "राजगिरा आटा", category: "Grain Alternative", icon: "wheat", note: "High-protein paratha"),
                FoodItem(name: "Fruits", hindiName: "फल", category: "Fruit", icon: "leaf.fill", note: "All fresh fruits"),
                FoodItem(name: "Potatoes & Sweet Potato", hindiName: "आलू / शकरकंद", category: "Root Vegetable", icon: "carrot", note: "Root vegetables permitted"),
                FoodItem(name: "Milk & Curd", hindiName: "दूध और दही", category: "Dairy", icon: "cup.and.saucer", note: "Fresh dairy products"),
                FoodItem(name: "Peanuts & Dry Fruits", hindiName: "मूंगफली और मेवे", category: "Nut", icon: "flame", note: "Energy-dense snacking"),
                FoodItem(name: "Sendha Namak (Rock Salt)", hindiName: "सेंधा नमक", category: "Salt", icon: "drop", note: "The only salt allowed")
            ],
            prohibited: [
                FoodItem(name: "Rice & Wheat", hindiName: "चावल और गेहूँ", category: "Grain", icon: "xmark.circle", note: "All regular grains strictly avoided"),
                FoodItem(name: "All Lentils & Beans", hindiName: "दालें", category: "Legume", icon: "xmark.circle", note: "Dal, rajma, chana etc."),
                FoodItem(name: "Common Salt", hindiName: "सामान्य नमक", category: "Salt", icon: "xmark.circle", note: "Use Sendha Namak only"),
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Strictly avoided"),
                FoodItem(name: "Mustard Oil", hindiName: "सरसों का तेल", category: "Oil", icon: "xmark.circle", note: "Use ghee instead")
            ]
        ),

        // ── Navratri ─────────────────────────────────────────
        ObservanceFoodSet(
            id: "navratri",
            observanceName: "Navratri",
            hindiName: "नवरात्रि",
            dietarySummary: "Sattvic grain-free fast for 9 days. Kuttu, singhara, sabudana are staples.",
            allowed: [
                FoodItem(name: "Kuttu Atta Rotis", hindiName: "कुट्टू की रोटी", category: "Grain Alternative", icon: "wheat", note: "Staple Navratri bread"),
                FoodItem(name: "Singhara Halwa", hindiName: "सिंघाड़ा हलवा", category: "Sweet", icon: "flame", note: "Rich water chestnut dessert"),
                FoodItem(name: "Sabudana Khichdi", hindiName: "साबूदाना खिचड़ी", category: "Main", icon: "circle.grid.3x3", note: "With peanuts and potato"),
                FoodItem(name: "Makhana (Fox Nuts)", hindiName: "मखाना", category: "Snack", icon: "flame", note: "Roasted or in kheer"),
                FoodItem(name: "Fruits & Milk", hindiName: "फल और दूध", category: "Dairy/Fruit", icon: "cup.and.saucer", note: "All fresh fruits, paneer, curd"),
                FoodItem(name: "Sendha Namak & Rock Sugar", hindiName: "सेंधा नमक / मिश्री", category: "Sweetener", icon: "drop", note: "Only rock salt and mishri"),
                FoodItem(name: "Ghee", hindiName: "घी", category: "Fat", icon: "drop", note: "For cooking, no other oils")
            ],
            prohibited: [
                FoodItem(name: "All Grains & Lentils", hindiName: "अनाज और दालें", category: "Grain", icon: "xmark.circle", note: "Rice, wheat, dal strictly avoided"),
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Tamasic foods avoided"),
                FoodItem(name: "Common Salt", hindiName: "सामान्य नमक", category: "Salt", icon: "xmark.circle", note: "Only sendha namak"),
                FoodItem(name: "Non-Veg & Alcohol", hindiName: "माँस और शराब", category: "Prohibited", icon: "xmark.circle", note: "Strictly forbidden"),
                FoodItem(name: "Refined Sugar", hindiName: "चीनी", category: "Processed", icon: "xmark.circle", note: "Use mishri or jaggery instead")
            ]
        ),

        // ── Pradosh Vrat ─────────────────────────────────────
        ObservanceFoodSet(
            id: "pradosh",
            observanceName: "Pradosh Vrat",
            hindiName: "प्रदोष व्रत",
            dietarySummary: "Fast from sunrise to moonrise. Milk-based offerings to Shiva. Light sattvic diet.",
            allowed: [
                FoodItem(name: "Milk & Milk Products", hindiName: "दूध और दूध से बने", category: "Dairy", icon: "cup.and.saucer", note: "Milk is primary offering to Shiva"),
                FoodItem(name: "Fruits", hindiName: "फल", category: "Fruit", icon: "leaf.fill", note: "All fresh seasonal fruits"),
                FoodItem(name: "Root Vegetables", hindiName: "कंद-मूल", category: "Root Vegetable", icon: "carrot", note: "Potatoes, sweet potatoes"),
                FoodItem(name: "Dry Fruits & Nuts", hindiName: "मेवे", category: "Nut", icon: "flame", note: "Almonds, cashews, walnuts"),
                FoodItem(name: "Sabudana Dishes", hindiName: "साबूदाना", category: "Grain Alternative", icon: "circle.grid.3x3", note: "Khichdi, vada, kheer")
            ],
            prohibited: [
                FoodItem(name: "Grains & Lentils", hindiName: "अनाज और दालें", category: "Grain", icon: "xmark.circle", note: "Rice, wheat, dal avoided"),
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Tamasic foods avoided"),
                FoodItem(name: "Common Salt", hindiName: "सामान्य नमक", category: "Salt", icon: "xmark.circle", note: "Use sendha namak"),
                FoodItem(name: "Non-Veg", hindiName: "माँस", category: "Non-Veg", icon: "xmark.circle", note: "Strictly avoided")
            ]
        ),

        // ── Purnima (Full Moon) ──────────────────────────────
        ObservanceFoodSet(
            id: "purnima",
            observanceName: "Purnima",
            hindiName: "पूर्णिमा",
            dietarySummary: "Single afternoon meal. Fruits, milk, and light sattvic food. No common salt.",
            allowed: [
                FoodItem(name: "Fruits", hindiName: "फल", category: "Fruit", icon: "leaf.fill", note: "Seasonal variety, banana, apple, pomegranate"),
                FoodItem(name: "Milk & Curd", hindiName: "दूध और दही", category: "Dairy", icon: "cup.and.saucer", note: "Fresh dairy products"),
                FoodItem(name: "Makhana Kheer", hindiName: "मखाना खीर", category: "Sweet", icon: "flame", note: "Saffron-infused fox nut pudding"),
                FoodItem(name: "Light Sabudana", hindiName: "साबूदाना", category: "Grain Alternative", icon: "circle.grid.3x3", note: "Small portion permitted")
            ],
            prohibited: [
                FoodItem(name: "Heavy Meals", hindiName: "भारी भोजन", category: "Meal", icon: "xmark.circle", note: "Only one light afternoon meal"),
                FoodItem(name: "Grains & Legumes", hindiName: "अनाज और दालें", category: "Grain", icon: "xmark.circle", note: "Avoided on full-moon fast"),
                FoodItem(name: "Common Salt", hindiName: "सामान्य नमक", category: "Salt", icon: "xmark.circle", note: "Sendha namak only"),
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Tamasic foods avoided"),
                FoodItem(name: "Non-Veg & Alcohol", hindiName: "माँस और शराब", category: "Prohibited", icon: "xmark.circle", note: "Strictly forbidden")
            ]
        ),

        // ── Amavasya (New Moon) ──────────────────────────────
        ObservanceFoodSet(
            id: "amavasya",
            observanceName: "Amavasya",
            hindiName: "अमावस्या",
            dietarySummary: "Water or light liquids until Shradh timing. Ancestral remembrance.",
            allowed: [
                FoodItem(name: "Water & Lemon Water", hindiName: "पानी / नींबू पानी", category: "Liquid", icon: "drop", note: "Primary sustenance"),
                FoodItem(name: "Milk", hindiName: "दूध", category: "Dairy", icon: "cup.and.saucer", note: "Plain warm milk"),
                FoodItem(name: "Light Fruits (after Shradh)", hindiName: "फल", category: "Fruit", icon: "leaf.fill", note: "After tarpan rituals")
            ],
            prohibited: [
                FoodItem(name: "Solid Food (until Shradh)", hindiName: "ठोस भोजन", category: "Meal", icon: "xmark.circle", note: "Liquids only until ritual time"),
                FoodItem(name: "Grains & Cooked Food", hindiName: "अनाज और पका भोजन", category: "Grain", icon: "xmark.circle", note: "Until after evening Shradh"),
                FoodItem(name: "Onion, Garlic, Non-Veg", hindiName: "प्याज़, लहसुन, माँस", category: "Tamasic", icon: "xmark.circle", note: "Tamasic foods strictly avoided"),
                FoodItem(name: "Spicy & Fried Food", hindiName: "तीखा और तला भोजन", category: "Rajasic", icon: "xmark.circle", note: "Rajasic food disturbs ancestral rites"),
                FoodItem(name: "Alcohol & Tobacco", hindiName: "शराब और तंबाकू", category: "Intoxicant", icon: "xmark.circle", note: "All intoxicants avoided"),
                FoodItem(name: "Common Salt", hindiName: "सामान्य नमक", category: "Salt", icon: "xmark.circle", note: "Use sendha namak")
            ]
        ),

        // ── Chaturthi (Ganesha) ──────────────────────────────
        ObservanceFoodSet(
            id: "chaturthi",
            observanceName: "Chaturthi",
            hindiName: "चतुर्थी",
            dietarySummary: "Fast until moonrise. Modak and sattvic meal after. No onion or garlic.",
            allowed: [
                FoodItem(name: "Modak", hindiName: "मोदक", category: "Prasad", icon: "flame", note: "Lord Ganesha's favorite sweet — steamed or fried"),
                FoodItem(name: "Fruits & Milk", hindiName: "फल और दूध", category: "Dairy/Fruit", icon: "cup.and.saucer", note: "Fresh fruits, milk, curd"),
                FoodItem(name: "Sattvic Meal (after moonrise)", hindiName: "सात्विक भोजन", category: "Meal", icon: "leaf", note: "Light vegetarian meal"),
                FoodItem(name: "Laddu & Kheer", hindiName: "लड्डू और खीर", category: "Sweet", icon: "flame", note: "Traditional prasad offerings"),
                FoodItem(name: "Dry Fruits", hindiName: "मेवे", category: "Nut", icon: "flame", note: "Almonds, cashews during fast")
            ],
            prohibited: [
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Strictly avoided for Ganesha fast"),
                FoodItem(name: "Non-Veg", hindiName: "माँस", category: "Non-Veg", icon: "xmark.circle", note: "Strictly vegetarian"),
                FoodItem(name: "Alcohol", hindiName: "शराब", category: "Intoxicant", icon: "xmark.circle", note: "All intoxicants avoided"),
                FoodItem(name: "Food Before Moonrise", hindiName: "चंद्रोदय से पहले भोजन", category: "Timing", icon: "xmark.circle", note: "Fast continues until moon is sighted")
            ]
        ),

        // ── Shivaratri ───────────────────────────────────────
        ObservanceFoodSet(
            id: "shivaratri",
            observanceName: "Maha Shivaratri",
            hindiName: "महा शिवरात्रि",
            dietarySummary: "Night-long vigil. Water and milk only. Bel patra and dhatura offerings to Shiva.",
            allowed: [
                FoodItem(name: "Water", hindiName: "जल", category: "Liquid", icon: "drop", note: "Primary sustenance during vigil"),
                FoodItem(name: "Milk", hindiName: "दूध", category: "Dairy", icon: "cup.and.saucer", note: "Offered to Shiva, then consumed"),
                FoodItem(name: "Fruits (minimal)", hindiName: "फल", category: "Fruit", icon: "leaf.fill", note: "Bel fruit especially auspicious"),
                FoodItem(name: "Bhaang Thandai (regional)", hindiName: "भांग ठंडाई", category: "Traditional", icon: "cup.and.saucer", note: "Traditional in parts of North India")
            ],
            prohibited: [
                FoodItem(name: "All Solid Food", hindiName: "ठोस भोजन", category: "Meal", icon: "xmark.circle", note: "Strict liquid fast"),
                FoodItem(name: "Grains & Cooked Food", hindiName: "अनाज और पका भोजन", category: "Grain", icon: "xmark.circle", note: "Not permitted"),
                FoodItem(name: "Onion, Garlic, Non-Veg", hindiName: "प्याज़, लहसुन, माँस", category: "Tamasic", icon: "xmark.circle", note: "All tamasic foods forbidden"),
                FoodItem(name: "Sleep", hindiName: "नींद", category: "Practice", icon: "xmark.circle", note: "Night-long jagaran (vigil) is observed")
            ]
        ),

        // ── Janmashtami ─────────────────────────────────────
        ObservanceFoodSet(
            id: "janmashtami",
            observanceName: "Krishna Janmashtami",
            hindiName: "कृष्ण जन्माष्टमी",
            dietarySummary: "Fast until midnight (Krishna's birth time). Panchamrit and fruits after.",
            allowed: [
                FoodItem(name: "Water", hindiName: "जल", category: "Liquid", icon: "drop", note: "Until midnight"),
                FoodItem(name: "Fruits", hindiName: "फल", category: "Fruit", icon: "leaf.fill", note: "Consumed after midnight puja"),
                FoodItem(name: "Panchamrit", hindiName: "पंचामृत", category: "Prasad", icon: "cup.and.saucer", note: "Mix of milk, curd, ghee, honey, sugar — first prasad"),
                FoodItem(name: "Makhan-Mishri", hindiName: "मक्खन-मिश्री", category: "Prasad", icon: "flame", note: "Krishna's beloved butter with rock sugar"),
                FoodItem(name: "Dhaniya Panjiri", hindiName: "धनिया पंजीरी", category: "Prasad", icon: "flame", note: "Roasted coriander seed prasad")
            ],
            prohibited: [
                FoodItem(name: "All Food Until Midnight", hindiName: "आधी रात तक सब कुछ", category: "Timing", icon: "xmark.circle", note: "Strict fast until Krishna's birth"),
                FoodItem(name: "Grains", hindiName: "अनाज", category: "Grain", icon: "xmark.circle", note: "No grains even after midnight"),
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Tamasic foods avoided"),
                FoodItem(name: "Non-Veg", hindiName: "माँस", category: "Non-Veg", icon: "xmark.circle", note: "Strictly vegetarian")
            ]
        ),

        // ── Chhath Puja ─────────────────────────────────────
        ObservanceFoodSet(
            id: "chhath",
            observanceName: "Chhath Puja",
            hindiName: "छठ पूजा",
            dietarySummary: "36-hour nirjala (waterless) fast. Thekua and seasonal fruits as prasad.",
            allowed: [
                FoodItem(name: "Thekua", hindiName: "ठेकुआ", category: "Prasad", icon: "flame", note: "Traditional wheat-jaggery cookie, the primary prasad"),
                FoodItem(name: "Seasonal Fruits", hindiName: "मौसमी फल", category: "Fruit", icon: "leaf.fill", note: "Sugarcane, banana, coconut, amla"),
                FoodItem(name: "Arwa Chawal (unpolished rice)", hindiName: "अरवा चावल", category: "Grain", icon: "wheat", note: "For prasad preparation only"),
                FoodItem(name: "Ghee & Jaggery", hindiName: "घी और गुड़", category: "Sweetener", icon: "drop", note: "Used in prasad preparation")
            ],
            prohibited: [
                FoodItem(name: "Water (during 36hr fast)", hindiName: "पानी", category: "Liquid", icon: "xmark.circle", note: "Nirjala — no water during fast period"),
                FoodItem(name: "All Cooked Food", hindiName: "पका भोजन", category: "Meal", icon: "xmark.circle", note: "Nothing except prasad"),
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Tamasic foods forbidden"),
                FoodItem(name: "Non-Veg & Alcohol", hindiName: "माँस और शराब", category: "Prohibited", icon: "xmark.circle", note: "Strictly forbidden")
            ]
        ),

        // ── Festival (generic for non-fasting festivals) ────
        ObservanceFoodSet(
            id: "festival",
            observanceName: "Festival Day",
            hindiName: "त्योहार",
            dietarySummary: "Celebrate with sattvic prasad. Share food as charity (anna daan).",
            allowed: [
                FoodItem(name: "Sattvic Sweets", hindiName: "सात्विक मिठाई", category: "Sweet", icon: "flame", note: "Laddu, barfi, halwa"),
                FoodItem(name: "Prasad Offerings", hindiName: "प्रसाद", category: "Prasad", icon: "flame", note: "Prepared with devotion"),
                FoodItem(name: "Fresh Fruits", hindiName: "ताज़े फल", category: "Fruit", icon: "leaf.fill", note: "Offered to deity first"),
                FoodItem(name: "Sattvic Meal", hindiName: "सात्विक भोजन", category: "Meal", icon: "leaf", note: "Balanced vegetarian meal"),
                FoodItem(name: "Milk & Dairy", hindiName: "दूध और पनीर", category: "Dairy", icon: "cup.and.saucer", note: "Fresh dairy products")
            ],
            prohibited: [
                FoodItem(name: "Onion & Garlic", hindiName: "प्याज़ और लहसुन", category: "Tamasic", icon: "xmark.circle", note: "Avoided on sacred days"),
                FoodItem(name: "Non-Veg", hindiName: "माँस", category: "Non-Veg", icon: "xmark.circle", note: "Vegetarian on festival days"),
                FoodItem(name: "Alcohol", hindiName: "शराब", category: "Intoxicant", icon: "xmark.circle", note: "Intoxicants avoided")
            ]
        ),

        // ── Celebration (non-fasting, e.g., Holi, Dussehra) ─
        ObservanceFoodSet(
            id: "celebration",
            observanceName: "Celebration Day",
            hindiName: "उत्सव",
            dietarySummary: "Enjoy festive foods. Moderation and sharing are encouraged.",
            allowed: [
                FoodItem(name: "Festive Sweets", hindiName: "मिठाइयाँ", category: "Sweet", icon: "flame", note: "Gujiya (Holi), jalebi, laddu"),
                FoodItem(name: "Thandai", hindiName: "ठंडाई", category: "Drink", icon: "cup.and.saucer", note: "Traditional spiced milk drink for Holi"),
                FoodItem(name: "Seasonal Delicacies", hindiName: "मौसमी पकवान", category: "Special", icon: "flame", note: "Region-specific festival foods"),
                FoodItem(name: "Fruits & Dry Fruits", hindiName: "फल और मेवे", category: "Fruit", icon: "leaf.fill", note: "Shared as gifts"),
                FoodItem(name: "Sattvic Feast", hindiName: "सात्विक भोज", category: "Meal", icon: "leaf", note: "Celebrate with family and community")
            ],
            prohibited: [
                FoodItem(name: "Excess & Waste", hindiName: "अधिकता और बर्बादी", category: "Practice", icon: "xmark.circle", note: "Eat mindfully, share generously")
            ]
        )
    ]

    // MARK: - Legacy Compatibility Accessors

    static var allowedFoods: [FoodItem] { regularDay.allowed }
    static var prohibitedFoods: [FoodItem] { regularDay.prohibited }
    static var ekadashiAllowed: [FoodItem] { allObservances["ekadashi"]?.allowed ?? [] }
    static var ekadashiProhibited: [FoodItem] { allObservances["ekadashi"]?.prohibited ?? [] }
}

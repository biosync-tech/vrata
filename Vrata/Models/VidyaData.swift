import Foundation

/// A single daily wisdom entry — Sanskrit/Tamil shloka, translation, practical micro-action, and source.
struct VidyaEntry: Identifiable {
    let id: Int
    let sanskrit: String
    let translation: String
    let practice: String
    let source: String
    let topic: VidyaTopic
}

enum VidyaTopic: String, CaseIterable {
    case discipline   = "Discipline"
    case detachment   = "Detachment"
    case devotion     = "Devotion"
    case health       = "Health"
    case mind         = "Mind"
    case karma        = "Karma"
    case peace        = "Peace"
    case selfKnowledge = "Self-Knowledge"

    var icon: String {
        switch self {
        case .discipline:    return "flame"
        case .detachment:    return "leaf"
        case .devotion:      return "heart"
        case .health:        return "figure.mind.and.body"
        case .mind:          return "brain.head.profile"
        case .karma:         return "arrow.trianglehead.2.counterclockwise"
        case .peace:         return "moon.haze"
        case .selfKnowledge: return "sparkle"
        }
    }
}

/// 30 entries — one per tithi in the lunar month. Cycles naturally with the Panchang.
/// Sources span Bhagavad Gita, Upanishads, Yoga Sutras, Ashtavakra Gita,
/// Vivekachudamani, Srimad Bhagavatam, Narada Bhakti Sutras, Charaka Samhita,
/// Tirukkural, Kiratarjuniyam, and Puranas.
extension VidyaEntry {

    /// Returns today's wisdom based on the current tithi number (1–30).
    static func forTithi(_ tithiNumber: Int) -> VidyaEntry {
        let index = max(0, min(tithiNumber - 1, allEntries.count - 1))
        return allEntries[index]
    }

    static let allEntries: [VidyaEntry] = [

        // Tithi 1 — Pratipada (Shukla) · New moon, new beginning
        VidyaEntry(
            id: 1,
            sanskrit: "योगस्थः कुरु कर्माणि सङ्गं त्यक्त्वा धनञ्जय।\nसिद्ध्यसिद्ध्योः समो भूत्वा समत्वं योग उच्यते॥",
            translation: "Perform your duties established in yoga, abandoning attachment, O Arjuna. Be equal in success and failure — such equanimity is called yoga.",
            practice: "Begin one task today without attachment to its outcome. Let the doing be its own reward.",
            source: "Bhagavad Gita 2.48",
            topic: .detachment
        ),

        // Tithi 2 — Dwitiya · The rarest gifts
        VidyaEntry(
            id: 2,
            sanskrit: "दुर्लभं त्रयमेवैतद् देवानुग्रहहेतुकम्।\nमनुष्यत्वं मुमुक्षुत्वं महापुरुषसंश्रयः॥",
            translation: "Three things are rare and come only by divine grace: human birth, the burning desire for liberation, and the company of a great soul.",
            practice: "Honor your rare human birth — spend one hour today on your highest aspiration, not on distraction.",
            source: "Vivekachudamani 3 (Adi Shankaracharya, 8th c.)",
            topic: .selfKnowledge
        ),

        // Tithi 3 — Tritiya · Food as sadhana
        VidyaEntry(
            id: 3,
            sanskrit: "आहारशुद्धौ सत्त्वशुद्धिः सत्त्वशुद्धौ ध्रुवा स्मृतिः।\nस्मृतिलम्भे सर्वग्रन्थीनां विप्रमोक्षः॥",
            translation: "When food is pure, the mind becomes pure. When the mind is pure, memory becomes unwavering. When memory is steady, all the knots of the heart are released.",
            practice: "Eat one sattvic meal today — freshly prepared, light, and consumed in silence without a screen.",
            source: "Chandogya Upanishad 7.26.2",
            topic: .health
        ),

        // Tithi 4 — Chaturthi · The definition of yoga
        VidyaEntry(
            id: 4,
            sanskrit: "योगश्चित्तवृत्तिनिरोधः।",
            translation: "Yoga is the stilling of the fluctuations of the mind.",
            practice: "Sit without doing anything for two minutes. Just watch the breath arrive and leave.",
            source: "Yoga Sutras 1.2 (Patanjali, c. 4th c. CE)",
            topic: .mind
        ),

        // Tithi 5 — Panchami · Act, but release the fruit
        VidyaEntry(
            id: 5,
            sanskrit: "कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥",
            translation: "You have the right to perform your duty, but never to its fruits. Let not the fruit be your motive — nor let there be any attachment to inaction.",
            practice: "Complete one duty today purely for its own sake. No audience, no reward needed.",
            source: "Bhagavad Gita 2.47",
            topic: .karma
        ),

        // Tithi 6 — Shashthi · Universal loving-kindness
        VidyaEntry(
            id: 6,
            sanskrit: "सर्वे भवन्तु सुखिनः। सर्वे सन्तु निरामयाः।\nसर्वे भद्राणि पश्यन्तु। मा कश्चिद् दुःखभाग् भवेत्॥",
            translation: "May all beings be happy. May all be free from illness. May all see what is auspicious. May none suffer.",
            practice: "Silently offer well-being to three people — one you love, one you feel neutral toward, one you find difficult.",
            source: "Bṛhadāraṇyaka Upanishad 1.4.14",
            topic: .peace
        ),

        // Tithi 7 — Saptami · The nature of devotion
        VidyaEntry(
            id: 7,
            sanskrit: "सा त्वस्मिन् परमप्रेमरूपा।\nअमृतस्वरूपा च।",
            translation: "Devotion is of the nature of supreme love directed at the Divine — and it is itself of the nature of immortality.",
            practice: "Offer one act today — a meal, a breath, a kind word — as a gift to the Divine, expecting nothing in return.",
            source: "Narada Bhakti Sutras 2–3",
            topic: .devotion
        ),

        // Tithi 8 — Ashtami · The Beloved in all hearts
        VidyaEntry(
            id: 8,
            sanskrit: "ईश्वरः सर्वभूतानां हृद्देशेऽर्जुन तिष्ठति।\nभ्रामयन् सर्वभूतानि यन्त्रारूढानि मायया॥",
            translation: "The Supreme Lord dwells in the hearts of all beings, O Arjuna, causing all beings to turn as if mounted on a machine by His divine power.",
            practice: "Look into the face of each person you meet today and silently acknowledge the same Presence within them.",
            source: "Bhagavad Gita 18.61",
            topic: .devotion
        ),

        // Tithi 9 — Navami · The body as instrument of dharma
        VidyaEntry(
            id: 9,
            sanskrit: "शरीरमाद्यं खलु धर्मसाधनम्।",
            translation: "The body is indeed the primary instrument for fulfilling dharma.",
            practice: "Honor your body today — rest if tired, move if stagnant, nourish if depleted. To neglect it is to abandon the instrument.",
            source: "Kumarasambhava 5.33 (Kalidasa, 4th–5th c. CE)",
            topic: .health
        ),

        // Tithi 10 — Dashami · The mind: friend or enemy
        VidyaEntry(
            id: 10,
            sanskrit: "मनः एव मनुष्याणां कारणं बन्धमोक्षयोः।\nबन्धाय विषयासक्तं मुक्त्यै निर्विषयं स्मृतम्॥",
            translation: "The mind alone is the cause of bondage and liberation for human beings. When attached to sense-objects, it is the cause of bondage; when free of them, it is the cause of liberation.",
            practice: "Observe one habitual mental loop today — a craving, a worry, a judgment — without following it.",
            source: "Amritabindu Upanishad 2",
            topic: .mind
        ),

        // Tithi 11 — Ekadashi (Shukla) · Sacred fast
        VidyaEntry(
            id: 11,
            sanskrit: "एकादश्यां तु कर्तव्यम् उपवासं विशेषतः।\nसर्वपापहरं पुण्यं सर्वकामफलप्रदम्॥",
            translation: "The fast of Ekadashi is especially to be observed. It destroys all accumulated karmas, is supremely auspicious, and fulfills all virtuous aspirations.",
            practice: "Let each moment of hunger today become a moment of remembrance — the fast itself is the prayer.",
            source: "Padma Purana, Uttara Khanda 23.2",
            topic: .discipline
        ),

        // Tithi 12 — Dwadashi · Liberation is the absence of craving
        VidyaEntry(
            id: 12,
            sanskrit: "मोक्षो विषयवैरस्यं बन्धो वैषयिको रसः।\nएतावदेव विज्ञानं यथेच्छसि तथा कुरु॥",
            translation: "Liberation is the abandonment of craving for sense-objects. Bondage is the relish for them. This is the whole of wisdom — now do as you wish.",
            practice: "Name one craving that holds you. Practice wanting it a little less — not by force, but by seeing it clearly.",
            source: "Ashtavakra Gita 1.11",
            topic: .detachment
        ),

        // Tithi 13 — Trayodashi · Pradosh — twilight stillness
        VidyaEntry(
            id: 13,
            sanskrit: "प्रदोषे शिवपूजायां विधिना यः समाचरेत्।\nसर्वपापविनिर्मुक्तो शिवसायुज्यमाप्नुयात्॥",
            translation: "One who worships the Supreme at twilight with proper devotion is freed from all accumulated karmas and attains union with the Infinite.",
            practice: "At dusk today, pause for thirty seconds of complete inner silence. Let the day dissolve before the night begins.",
            source: "Skanda Purana, Shiva Rahasya 11.18",
            topic: .devotion
        ),

        // Tithi 14 — Chaturdashi · Lead me to the real
        VidyaEntry(
            id: 14,
            sanskrit: "असतो मा सद्गमय।\nतमसो मा ज्योतिर्गमय।\nमृत्योर्मा अमृतं गमय।",
            translation: "Lead me from the unreal to the real.\nFrom darkness to light.\nFrom death to immortality.",
            practice: "Identify one illusion you've been holding — a fear-based story, a false belief about yourself — and let it go today.",
            source: "Bṛhadāraṇyaka Upanishad 1.3.28",
            topic: .selfKnowledge
        ),

        // Tithi 15 — Purnima · The wholeness that never diminishes
        VidyaEntry(
            id: 15,
            sanskrit: "ॐ पूर्णमदः पूर्णमिदं पूर्णात् पूर्णमुदच्यते।\nपूर्णस्य पूर्णमादाय पूर्णमेवावशिष्यते॥",
            translation: "That is whole. This is whole. From the whole, the whole arises. Even after the whole is taken from the whole, the whole alone remains.",
            practice: "Under tonight's full moon, contemplate this: you are already complete. Nothing essential is missing.",
            source: "Isha Upanishad, Shanti Patha",
            topic: .peace
        ),

        // Tithi 16 — Pratipada (Krishna) · The highest dharma
        VidyaEntry(
            id: 16,
            sanskrit: "स वै पुंसां परो धर्मो यतो भक्तिरधोक्षजे।\nअहैतुक्यप्रतिहता ययात्मा सम्प्रसीदति॥",
            translation: "The supreme duty of human beings is that from which arises unmotivated, uninterrupted devotion to the transcendent — through which the soul is wholly at peace.",
            practice: "Before your next action, pause and ask: am I acting from love, or from fear? Then choose.",
            source: "Srimad Bhagavatam 1.2.6",
            topic: .devotion
        ),

        // Tithi 17 — Dwitiya (Krishna) · Reverence for food
        VidyaEntry(
            id: 17,
            sanskrit: "अन्नं न निन्द्यात्। तद्व्रतम्।\nअन्नं न परिचक्षीत। तद्व्रतम्।\nअन्नं बहु कुर्वीत। तद्व्रतम्।",
            translation: "Do not disrespect food — this is a vow. Do not waste food — this is a vow. Produce food abundantly — this is a vow.",
            practice: "Receive your next meal in complete silence for the first five bites — no screen, no distraction, just gratitude.",
            source: "Taittiriya Upanishad 3.8",
            topic: .health
        ),

        // Tithi 18 — Tritiya (Krishna) · Dharma always rises again
        VidyaEntry(
            id: 18,
            sanskrit: "यदा यदा हि धर्मस्य ग्लानिर्भवति भारत।\nअभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम्॥",
            translation: "Whenever dharma declines and adharma rises, O Arjuna, then I manifest Myself.",
            practice: "Stand for one small right thing today — even if inconvenient, uncomfortable, or unrecognized.",
            source: "Bhagavad Gita 4.7",
            topic: .karma
        ),

        // Tithi 19 — Chaturthi (Krishna) · Prevent future suffering now
        VidyaEntry(
            id: 19,
            sanskrit: "हेयं दुःखमनागतम्।",
            translation: "The suffering that has not yet come is to be avoided.",
            practice: "Name one habit forming now that will bring pain later — and redirect it before it takes root.",
            source: "Yoga Sutras 2.16 (Patanjali)",
            topic: .mind
        ),

        // Tithi 20 — Panchami (Krishna) · The chain of wisdom
        VidyaEntry(
            id: 20,
            sanskrit: "विद्या ददाति विनयं विनयाद् याति पात्रताम्।\nपात्रत्वाद् धनमाप्नोति धनाद् धर्मं ततः सुखम्॥",
            translation: "Knowledge gives humility. From humility comes worthiness. From worthiness flows abundance. From abundance, dharma. From dharma, lasting happiness.",
            practice: "Learn one thing today and pass it on to someone — without waiting until you feel like an expert.",
            source: "Hitopadesha, Introduction (Narayana Pandita, 12th c.)",
            topic: .selfKnowledge
        ),

        // Tithi 21 — Shashthi (Krishna) · Ancient Tamil wisdom
        VidyaEntry(
            id: 21,
            sanskrit: "அகர முதல எழுத்தெல்லாம் ஆதி\nபகவன் முதற்றே உலகு.",
            translation: "As the letter 'A' is first among all letters, so the primal God is first in all the world.",
            practice: "Begin every task today with a single breath of acknowledgment — a small act of remembering what is first.",
            source: "Tirukkural 1 (Thiruvalluvar, c. 1st–5th c. CE) · Tamil",
            topic: .peace
        ),

        // Tithi 22 — Saptami (Krishna) · The Self is not for the weak
        VidyaEntry(
            id: 22,
            sanskrit: "नायमात्मा बलहीनेन लभ्यः।\nन च प्रमादात् तपसो वाप्यलिङ्गात्॥",
            translation: "This Self cannot be attained by one who is weak — nor by carelessness, nor by mere outward austerity.",
            practice: "Do one thing today that genuinely challenges you. Courage is the beginning of realization.",
            source: "Mundaka Upanishad 3.2.4",
            topic: .discipline
        ),

        // Tithi 23 — Ashtami (Krishna) · The unborn Lord
        VidyaEntry(
            id: 23,
            sanskrit: "यो मामजमनादिं च वेत्ति लोकमहेश्वरम्।\nअसम्मूढः स मर्त्येषु सर्वपापैः प्रमुच्यते॥",
            translation: "One who knows Me as unborn, without beginning, the great Lord of all worlds — that person, undeluded among mortals, is freed from all past actions.",
            practice: "Contemplate what is eternal — the unchanging witness behind every thought, sensation, and experience.",
            source: "Bhagavad Gita 10.3",
            topic: .devotion
        ),

        // Tithi 24 — Navami (Krishna) · The rarity of beneficial speech
        VidyaEntry(
            id: 24,
            sanskrit: "हितं मनोहारि च दुर्लभं वचः।",
            translation: "Speech that is both beneficial and pleasing to hear is exceedingly rare.",
            practice: "Before speaking, ask: is this true? Is this kind? Is this necessary? If not all three, choose silence.",
            source: "Kiratarjuniyam 2.5 (Bharavi, 7th c. CE)",
            topic: .karma
        ),

        // Tithi 25 — Dashami (Krishna) · Moderation as the path
        VidyaEntry(
            id: 25,
            sanskrit: "युक्ताहारविहारस्य युक्तचेष्टस्य कर्मसु।\nयुक्तस्वप्नावबोधस्य योगो भवति दुःखहा॥",
            translation: "For one who is moderate in eating and recreation, balanced in action, and regulated in sleep and waking — yoga destroys all sorrow.",
            practice: "Eat to two-thirds capacity today. Leave space — in the belly, in the schedule, in the mind.",
            source: "Bhagavad Gita 6.17",
            topic: .health
        ),

        // Tithi 26 — Ekadashi (Krishna) · Sacred fast, waning moon
        VidyaEntry(
            id: 26,
            sanskrit: "एकादशी व्रतं सर्व-व्रतेषु उत्तमं स्मृतम्।\nतस्मात् सर्वप्रयत्नेन कर्तव्यं सर्वदा बुधैः॥",
            translation: "The Ekadashi fast is remembered as the highest among all fasts. Therefore the wise should observe it with full effort, always.",
            practice: "Whether full fast or partial, let today's abstinence be a conscious offering — emptiness as a form of prayer.",
            source: "Garuda Purana 1.124.5",
            topic: .discipline
        ),

        // Tithi 27 — Dwadashi (Krishna) · Practice and release
        VidyaEntry(
            id: 27,
            sanskrit: "अभ्यासवैराग्याभ्यां तन्निरोधः।",
            translation: "The stilling of the mind's fluctuations comes through sustained practice and non-attachment.",
            practice: "Return to your practice today — not because you feel like it, but because you have chosen it.",
            source: "Yoga Sutras 1.12 (Patanjali)",
            topic: .detachment
        ),

        // Tithi 28 — Trayodashi (Krishna) · The chain of craving
        VidyaEntry(
            id: 28,
            sanskrit: "ध्यायतो विषयान् पुंसः सङ्गस्तेषूपजायते।\nसङ्गात् सञ्जायते कामः कामात् क्रोधोऽभिजायते॥",
            translation: "By dwelling on sense-objects, attachment arises. From attachment springs desire. From desire, anger is born — and from anger, everything is lost.",
            practice: "Notice one craving today. Instead of acting on it, simply watch it arise — and watch it pass like a cloud.",
            source: "Bhagavad Gita 2.62",
            topic: .mind
        ),

        // Tithi 29 — Chaturdashi (Krishna) · Enjoy by renouncing
        VidyaEntry(
            id: 29,
            sanskrit: "ईशावास्यमिदं सर्वं यत्किञ्च जगत्यां जगत्।\nतेन त्यक्तेन भुञ्जीथाः मा गृधः कस्यस्विद् धनम्॥",
            translation: "All this — whatever moves in this living world — is covered by the Lord. Enjoy by renouncing. Do not covet — for whose is wealth?",
            practice: "Release one thing you have been clinging to — a grudge, an expectation, a possession — and feel what opens.",
            source: "Isha Upanishad 1",
            topic: .detachment
        ),

        // Tithi 30 — Amavasya · Dark moon, inner light
        VidyaEntry(
            id: 30,
            sanskrit: "तमेव भान्तमनुभाति सर्वं तस्य भासा सर्वमिदं विभाति।",
            translation: "It is by His light alone that everything else shines. By His radiance, all this is illumined.",
            practice: "Sit in darkness for a few minutes tonight. Find the awareness that illumines even darkness — it was never absent.",
            source: "Katha Upanishad 2.2.15",
            topic: .selfKnowledge
        ),
    ]
}

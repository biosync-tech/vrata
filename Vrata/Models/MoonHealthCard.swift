//
//  MoonHealthCard.swift
//  Vrata
//
//  Ancient Vedic and Ayurvedic wisdom linking the Moon to human health.
//  Each card is surfaced based on the current tithi and paksha.
//

import Foundation

// MARK: - Paksha Tag

enum PakshaTag: String, Codable, Sendable {
    case shukla
    case krishna
    case purnima
    case amavasya
    case ekadashi
    case any
}

// MARK: - Moon Health Card

struct MoonHealthCard: Identifiable, Codable, Sendable, Equatable {
    let id: Int
    let title: String
    let source: String
    let healthDomain: String
    let body: String
    let pakshaTag: PakshaTag
    let triggerTithi: [Int]?
}

// MARK: - All Cards

extension MoonHealthCard {

    static let all: [MoonHealthCard] = [

        MoonHealthCard(
            id: 1,
            title: "Rasa Dhatu Waxes and Wanes with the Moon",
            source: "Charaka Samhita, Sutrasthana 28.4 & Ashtanga Hridayam 11.37",
            healthDomain: "Plasma / Immunity",
            body: "Charaka names Moon the lord of rasa dhatu — the primary tissue synthesized from digested food. In Shukla Paksha, rasa undergoes pushti (nourishment); in Krishna Paksha, kshaya (gradual release). Vagbhata lists the clinical signs of lunar depletion: pallor (pāṇḍutā), cold intolerance, and a slow, thin pulse. Since ojas — the substrate of immunity — is the finest distillate of rasa, the quality of your resistance is built across the full lunar month, not on any single day.",
            pakshaTag: .any,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 2,
            title: "Moon Was Born from the Mind",
            source: "Rigveda 10.90.13",
            healthDomain: "Mental Health",
            body: "Chandramā manaso jātaḥ — the Moon emerged from the mind of the primordial being. Every mental health protocol in Ayurveda — sleep, memory, grief, anxiety — traces back to lunar strength.",
            pakshaTag: .shukla,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 3,
            title: "107 Herb Species Assigned to Lunar Governance",
            source: "Atharvaveda 8.7.4 — Oshadhi Sukta",
            healthDomain: "Pharmacology",
            body: "Atharvaveda 8.7, the Oshadhi Sukta (Hymn to Plants), catalogues oshadhīḥ and assigns their medicinal potency to the Moon. Plants with milky sap (kshīrika) and those that flower nocturnally are designated soma-born. The text prescribes collection at moonrise, three nights before Purnima, when gravitational pull maximises sap pressure in stem tissue. Classical Ayurvedic pharmacy followed this lunar calendar explicitly — a practice modern ethnobotany studies have found still preserved in Himalayan herb-gathering communities.",
            pakshaTag: .krishna,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 4,
            title: "Moon Nourishes Every Plant on Earth",
            source: "Bhagavad Gita 15.13",
            healthDomain: "Herbal Medicine",
            body: "Becoming the Moon, I nourish all plants — Krishna states this directly. Herbs harvested at Full Moon have peak potency because lunar pull maximizes fluid concentration in plant tissue.",
            pakshaTag: .purnima,
            triggerTithi: [15]
        ),

        MoonHealthCard(
            id: 5,
            title: "Herb Collection Prescribed at Moonrise, Pre-Purnima",
            source: "Sushruta Samhita, Sutrasthana 36.8",
            healthDomain: "Herbal Medicine",
            body: "Sushruta prescribes collecting medicinal plants at moonrise in the three nights preceding Purnima. The harvester faces east, observes ritual silence, and selects only plants showing snigdha (unctuous, glossy) characteristics — a classical proxy for high resin, alkaloid, and moisture content. Ashwagandha, Shatavari, and Bala are the primary rasayana tonics designated for lunar-phase harvest. New Moon collection is contraindicated: the same plants, harvested at Amavasya, are classified as inferior in potency (hīna-vīrya).",
            pakshaTag: .any,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 6,
            title: "Chandramā Rasa-Dhātor Adhipatiḥ",
            source: "Charaka Samhita, Sutrasthana 28.8",
            healthDomain: "Physiology",
            body: "Charaka uses the exact phrase: chandramā rasa-dhātor adhipatiḥ — Moon is the presiding lord of rasa dhatu. Rasa is not blood; it is the nutrient-dense lymphatic fluid formed first from digested food, from which rakta (blood), māṃsa (muscle), medas (fat), asthi (bone), majja (marrow), and shukra (reproductive fluid) are each synthesized in sequence. Bloodletting (raktamoksha) was explicitly contraindicated in the three days around Purnima — full fluid pressure impairs clotting and wound closure.",
            pakshaTag: .any,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 7,
            title: "Waxing Moon Builds; Waning Moon Depletes",
            source: "Ashtanga Hridayam, Sutrasthana 3.11; Charaka Samhita, Sutrasthana 6.52",
            healthDomain: "Circadian Biology",
            body: "Ashtanga Hridayam's third chapter on daily regimen maps Shukla Paksha to bṛṃhaṇa — anabolic, tissue-building therapies — and Krishna Paksha to laṅghana — lightening and elimination therapies. Charaka confirms: bala (strength), māṃsa (muscle), and shukra (reproductive vitality) peak at Purnima, then diminish toward Amavasya. Classical Ayurveda used this cycle deliberately: rasayana (tonification) was begun at Pratipada; virechana (purgation) was administered in Krishna Paksha when the body's elimination tendency was greatest. Attempting detox during Shukla Paksha was contraindicated — like draining a vessel that is actively being filled.",
            pakshaTag: .any,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 8,
            title: "Fasting on Ekadashi Purifies the Body",
            source: "Padma Purana, Uttara Khanda 23.3; Charaka Samhita, Sutrasthana 27.349",
            healthDomain: "Gut Health",
            body: "The Padma Purana's Ekadashi mahatmya prescribes complete abstinence from all grains — not as mortification, but because dhanya (grains) are the heaviest foods for the digestive fire. Charaka Samhita's 27th Sutrasthana chapter classifies each grain by its demand on agni: rice, wheat, and legumes require maximum digestive effort. Restricting these every 14 days gives the intestinal tract recovery time between starch cycles. The 24-hour grain fast aligns with what modern gastroenterology calls 'intestinal rest' — reduction of fermentation byproducts that allows the gut mucosal lining to repair microdamage accumulated through continuous digestion. The Vedic Ekadashi prescription is a fortnightly biological reset timed to the lunar cycle.",
            pakshaTag: .ekadashi,
            triggerTithi: [11, 26]
        ),

        MoonHealthCard(
            id: 9,
            title: "New Moon Is Inauspicious for Surgery",
            source: "Sushruta Samhita, Sutrasthana 14.20; Ashtanga Hridayam, Sutrasthana 12.4",
            healthDomain: "Surgical Safety",
            body: "Sushruta's 14th Sutrasthana chapter, Shonita Varnaneeya (On the Nature of Blood), specifies conditions under which incision and bloodletting are absolutely contraindicated — listing Amavasya and Purnima alongside fever and extreme dehydration. The classical reasoning: at New Moon, rasa dhatu is at its nadir, tissue fluid volume is minimal, and blood viscosity is elevated, impairing wound perfusion. Vagbhata in Ashtanga Hridayam echoes this in the panchakarma preparation chapter: optimal timing for elective incision is Shukla Paksha, days 5–10, when rasa dhatu is rising and tissue healing capacity is maximal. The traditional Ashtavaidya surgical families of Kerala still follow lunar timing for panchakarma procedures today.",
            pakshaTag: .amavasya,
            triggerTithi: [29, 30]
        ),

        MoonHealthCard(
            id: 10,
            title: "Artava Cycle Mapped to the 29.5-Day Lunar Month",
            source: "Charaka Samhita, Sharirasthana 4.17",
            healthDomain: "Reproductive Health",
            body: "Charaka Sharirasthana 4.17 describes artava (menstrual fluid) as governed by chandrama, with the healthy cycle explicitly equated to the lunar month. Healthy artava is described as rakta-varna (clear red, not dark), non-foul, and flowing for 3–5 days — criteria whose quality Vagbhata says peaks in Shukla Paksha. The classical protocol: Pitta-cooling diet (pomegranate, amla, coconut) from tithi 8–15; reduced physical exertion, warm sesame oil on the lower abdomen, and minimal fasting in the 3 days around Amavasya.",
            pakshaTag: .shukla,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 11,
            title: "Full Moon Disturbs the Mind",
            source: "Charaka Samhita, Nidanasthana 7.15; Ashtanga Hridayam, Uttarasthana 6.7",
            healthDomain: "Psychiatry / Sleep",
            body: "Charaka's Nidanasthana 7 details the causes of unmada (mental disturbance), listing Purnima as an aggravating factor for all three mental doshas: vātika (anxiety, racing thoughts), paittika (rage, delusion), and kaphaja (emotional torpor). Vagbhata's Uttarasthana 6.7 specifies that Full Moon simultaneously intensifies both Pitta and Vata — producing sleep instability and heightened emotional reactivity. A 2013 study in Current Biology (Cajochen et al., University of Basel) documented that slow-wave deep sleep fell by 30% and melatonin secretion was delayed by 20 minutes on nights closest to Purnima in a controlled sleep laboratory — replicating Charaka's clinical observation through the lens of circadian biology.",
            pakshaTag: .purnima,
            triggerTithi: [13, 14, 15]
        ),

        MoonHealthCard(
            id: 12,
            title: "Moon Rules Reproductive Tissue",
            source: "Brihat Parashara Hora Shastra",
            healthDomain: "Fertility",
            body: "Shukra dhatu — reproductive tissue, the 7th and most refined layer — is under direct lunar governance. Weak Moon reduces reproductive vitality. Classical protocol: cooling diet, dairy, and lunar fasting.",
            pakshaTag: .shukla,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 13,
            title: "Moonlight Relieves Fever and Burning",
            source: "Mahabharata, Anushasana Parva",
            healthDomain: "Pitta / Inflammation",
            body: "Moonlight cools fevers and calms Pitta disorders. Chandrasnana (moon-bathing) is prescribed in classical Ayurveda for skin disorders and hyperacidity. Moonlight's cooling spectrum is explicitly distinguished from sunlight.",
            pakshaTag: .purnima,
            triggerTithi: [13, 14, 15]
        ),

        MoonHealthCard(
            id: 14,
            title: "Moon Governs Memory and the Subconscious",
            source: "Katha Upanishad",
            healthDomain: "Cognitive Health",
            body: "Moon governs chitta — the subconscious storehouse of memory. Lunar depletion shows as memory lapses, dream disturbance, and emotional reactivity. Classical intervention: abhyanga, adequate sleep, warm milk before bed.",
            pakshaTag: .krishna,
            triggerTithi: nil
        ),

        MoonHealthCard(
            id: 15,
            title: "Tridosha Imbalance Peaks at Purnima and Amavasya",
            source: "Charaka Samhita, Sutrasthana 6.47–52; Ashtanga Hridayam, Sutrasthana 3.11",
            healthDomain: "Preventive Medicine",
            body: "Charaka's sixth Sutrasthana chapter, Tasyashiteeya Adhyaya (seasonal regimen), designates Purnima and Amavasya as parva kala — biological junction points when all three doshas are simultaneously disturbed. Verses 6.47–52 specify the clinical protocol for these days: no heavy meals, no alcohol, no elective surgery, no initiation of new treatments. Vagbhata's Ashtanga Hridayam 3.11 provides the physiological explanation: at the lunar extremes, the nervous system (vata), metabolic fire (pitta), and lymphatic-immune tissue (kapha) are each at their peak perturbation, leaving the body maximally vulnerable. Classical texts compare the body at parva kala to a bow drawn to its fullest tension — any additional stress risks breaking the string. A light fast and early sleep on these days is the 5,000-year-old prescription for preventive medicine.",
            pakshaTag: .purnima,
            triggerTithi: [1, 15, 30]
            // Note: also applies to amavasya, handle in selection logic
        ),
    ]
}

import Foundation

/// Represents a cultural region of India that determines which festivals are shown
/// and how they are named. Festivals in the Hindu calendar vary significantly by region.
///
/// Regional logic:
/// - **North India** (UP, Rajasthan, MP, Bihar, Delhi, Haryana, Punjab):
///   Follows Purnimant calendar. Celebrates Karva Chauth, Chhath, Govardhan Puja,
///   Bhai Dooj, Holika Dahan prominently.
/// - **Maharashtra & Gujarat (West India)**:
///   Follows Amanta calendar. Gudi Padwa (Chaitra S.1) as New Year. Ganesh Chaturthi
///   is the biggest festival. Dahi Handi on Janmashtami.
/// - **South India (Karnataka, Andhra, Telangana)**:
///   Ugadi/Yugadi as New Year (Chaitra S.1). Unique Ekadashi names. Pongal overlap
///   with Makar Sankranti. Vaikuntha Ekadashi highly celebrated.
/// - **Tamil Nadu**:
///   Puthandu (Tamil New Year, mid-April solar). Thai Pongal as main harvest festival.
///   Aadi Perukku, Karthigai Deepam.
/// - **Kerala**:
///   Vishu (solar new year). Onam (not tithi-based, excluded). Thiruvonam.
/// - **Bengal & East India**:
///   Pohela Boishakh (Baisakhi region). Durga Puja paramount (Sharad Navratri).
///   Kali Puja on Diwali night. Jagaddhatri Puja.
/// - **Pan-India / All Regions**:
///   Diwali, Holi, Navratri, Makar Sankranti, Janmashtami, Ganesh Chaturthi,
///   Ram Navami, Maha Shivaratri, Raksha Bandhan, Dussehra — shown everywhere.
enum HinduRegion: String, CaseIterable, Identifiable, Codable {
    case panIndia = "pan_india"
    case northIndia = "north_india"
    case maharashtraGujarat = "maharashtra_gujarat"
    case southIndia = "south_india"       // Karnataka, AP, Telangana
    case tamilNadu = "tamil_nadu"
    case kerala = "kerala"
    case bengalEast = "bengal_east"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .panIndia:            return "All Regions"
        case .northIndia:          return "North India"
        case .maharashtraGujarat:  return "Maharashtra & Gujarat"
        case .southIndia:          return "South India (AP/KA/TS)"
        case .tamilNadu:           return "Tamil Nadu"
        case .kerala:              return "Kerala"
        case .bengalEast:          return "Bengal & East India"
        }
    }

    var shortName: String {
        switch self {
        case .panIndia:            return "All"
        case .northIndia:          return "North"
        case .maharashtraGujarat:  return "West"
        case .southIndia:          return "South"
        case .tamilNadu:           return "Tamil Nadu"
        case .kerala:              return "Kerala"
        case .bengalEast:          return "East"
        }
    }
}

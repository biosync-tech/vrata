import Foundation

// MARK: - Calendar Export Service

struct CalendarExportService {

    // MARK: - Public API

    /// Generates an ICS calendar file containing all provided sacred fasting events.
    /// - Parameters:
    ///   - events: The upcoming sacred events to include.
    ///   - year: Used as part of the output filename.
    /// - Returns: A file URL pointing to the generated .ics in the temp directory, or nil on failure.
    static func generateICS(events: [UpcomingEvent], year: Int) -> URL? {
        var lines: [String] = []

        // Calendar header
        lines += [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//Vrata//Sacred Days//EN",
            "X-WR-CALNAME:Vrata Sacred Days",
            "X-WR-CALDESC:Hindu fasting calendar from the Vrata app",
            "CALSCALE:GREGORIAN",
            "METHOD:PUBLISH"
        ]

        // One VEVENT per upcoming event
        for event in events {
            if let vevent = buildVEvent(for: event) {
                lines += vevent
            }
        }

        lines.append("END:VCALENDAR")

        let icsString = lines.joined(separator: "\r\n") + "\r\n"

        // Write to temp directory
        let fileName = "vrata_sacred_days_\(year).ics"
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        guard let data = icsString.data(using: .utf8) else { return nil }

        do {
            try data.write(to: fileURL, options: .atomic)
            return fileURL
        } catch {
            return nil
        }
    }

    // MARK: - Fasting Type Names

    /// Returns a human-readable fasting type name for a given fastingType id.
    static func fastingTypeName(_ id: String) -> String {
        switch id {
        case "ekadashi":      return "Ekadashi (26h, grain-free)"
        case "purnima":       return "Purnima (25h, cooling foods)"
        case "amavasya":      return "Amavasya (9h, warm liquids)"
        case "pradosh":       return "Pradosh Vrat (14h)"
        case "somvar":        return "Somvar Vrat (16h)"
        case "satyanarayan":  return "Satyanarayan (12h)"
        case "chaturthi":     return "Chaturthi"
        default:              return id
        }
    }

    // MARK: - Private Helpers

    private static func buildVEvent(for event: UpcomingEvent) -> [String]? {
        guard let dtStart = icsDate(from: event.date),
              let dtEnd   = icsDateNextDay(from: event.date) else { return nil }

        let uid     = "\(event.id)-vrata@biosync.com"
        let summary = buildSummary(for: event)
        let desc    = buildDescription(for: event)

        return [
            "BEGIN:VEVENT",
            "UID:\(uid)",
            "DTSTART;VALUE=DATE:\(dtStart)",
            "DTEND;VALUE=DATE:\(dtEnd)",
            "SUMMARY:\(escapeICSText(summary))",
            "DESCRIPTION:\(escapeICSDescription(desc))",
            "CATEGORIES:VRATA,FASTING",
            "STATUS:CONFIRMED",
            "TRANSP:TRANSPARENT",
            "END:VEVENT"
        ]
    }

    /// Produces the SUMMARY line: festival name if present, otherwise tithi + paksha.
    private static func buildSummary(for event: UpcomingEvent) -> String {
        if let festival = event.festivalName {
            return "\(festival) — \(event.tithiName)"
        }
        return "\(event.tithiName) — \(event.paksha) Paksha"
    }

    /// Produces the multi-line DESCRIPTION value (newlines encoded as \n for ICS).
    private static func buildDescription(for event: UpcomingEvent) -> String {
        let fastingName    = fastingTypeName(event.fastingType)
        let significanceTrimmed = String(event.significance.prefix(100))
        let illumination   = Int(event.moonIllumination)

        var parts: [String] = [
            "Fasting: \(fastingName)",
            "Deity: \(event.deity)",
            "Significance: \(significanceTrimmed)",
            "Lunar Month: \(event.lunarMonthName)",
            "Moon illumination: \(illumination)%"
        ]

        // Include transition note if the significance text contains transition info
        if event.significance.localizedCaseInsensitiveContains("transition") ||
           event.significance.localizedCaseInsensitiveContains("boundary") ||
           event.significance.localizedCaseInsensitiveContains("begins before sunrise") ||
           event.significance.localizedCaseInsensitiveContains("ends before sunrise") {
            parts.append("TransitionNote: Check local sunrise for exact timing")
        }

        return parts.joined(separator: "\\n")
    }

    // MARK: - Date Helpers

    /// Converts "yyyy-MM-dd" to ICS all-day date "yyyyMMdd".
    private static func icsDate(from dateString: String) -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        guard let date = formatter.date(from: dateString) else { return nil }

        let icsFormatter = DateFormatter()
        icsFormatter.dateFormat = "yyyyMMdd"
        icsFormatter.locale = Locale(identifier: "en_US_POSIX")
        return icsFormatter.string(from: date)
    }

    /// Returns the ICS date string for the day AFTER the given "yyyy-MM-dd" string
    /// (DTEND is exclusive in the iCal spec for all-day events).
    private static func icsDateNextDay(from dateString: String) -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        guard let date = formatter.date(from: dateString),
              let nextDay = Calendar(identifier: .gregorian).date(byAdding: .day, value: 1, to: date)
        else { return nil }

        let icsFormatter = DateFormatter()
        icsFormatter.dateFormat = "yyyyMMdd"
        icsFormatter.locale = Locale(identifier: "en_US_POSIX")
        return icsFormatter.string(from: nextDay)
    }

    // MARK: - ICS Text Escaping

    /// Escapes commas and semicolons in SUMMARY / single-value text fields.
    private static func escapeICSText(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: ";", with: "\\;")
            .replacingOccurrences(of: ",", with: "\\,")
    }

    /// Escapes commas, semicolons, and backslash-n sequences for DESCRIPTION
    /// (the description already uses literal `\n` as the newline separator).
    private static func escapeICSDescription(_ text: String) -> String {
        // Escape backslash first, then special chars, preserving the \n separators.
        // The parts joined by \n don't contain literal backslashes from user data,
        // but individual fields may contain commas/semicolons.
        let parts = text.components(separatedBy: "\\n")
        let escaped = parts.map { part in
            part
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: ";", with: "\\;")
                .replacingOccurrences(of: ",", with: "\\,")
        }
        return escaped.joined(separator: "\\n")
    }
}

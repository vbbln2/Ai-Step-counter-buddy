import SwiftUI

// Compiled into BOTH the iOS and watchOS targets.
// Defines Pixel's mood states and the step thresholds that drive them.

enum CompanionMood: String, Codable, CaseIterable, Equatable {
    case dying    // 0–999
    case weak     // 1000–4999
    case okay     // 5000–7499
    case happy    // 7500–9999
    case thriving // 10000+

    static func mood(for steps: Int) -> CompanionMood {
        switch steps {
        case ..<1000:  return .dying
        case ..<5000:  return .weak
        case ..<7500:  return .okay
        case ..<10000: return .happy
        default:       return .thriving
        }
    }

    var displayName: String {
        switch self {
        case .dying:    return "Critical"
        case .weak:     return "Weak"
        case .okay:     return "Okay"
        case .happy:    return "Happy"
        case .thriving: return "Thriving!"
        }
    }

    var stepRange: String {
        switch self {
        case .dying:    return "0–999 steps"
        case .weak:     return "1,000–4,999 steps"
        case .okay:     return "5,000–7,499 steps"
        case .happy:    return "7,500–9,999 steps"
        case .thriving: return "10,000+ steps"
        }
    }

    var color: Color {
        switch self {
        case .dying:    return Color(red: 0.55, green: 0.55, blue: 0.60)
        case .weak:     return Color(red: 0.55, green: 0.68, blue: 0.78)
        case .okay:     return Color(red: 0.30, green: 0.72, blue: 0.65)
        case .happy:    return Color(red: 0.20, green: 0.75, blue: 0.45)
        case .thriving: return Color(red: 0.10, green: 0.82, blue: 0.38)
        }
    }

    var backgroundColors: [Color] {
        switch self {
        case .dying:
            return [Color(red: 0.18, green: 0.18, blue: 0.22), Color(red: 0.12, green: 0.12, blue: 0.16)]
        case .weak:
            return [Color(red: 0.15, green: 0.22, blue: 0.32), Color(red: 0.10, green: 0.15, blue: 0.25)]
        case .okay:
            return [Color(red: 0.10, green: 0.25, blue: 0.30), Color(red: 0.08, green: 0.18, blue: 0.22)]
        case .happy:
            return [Color(red: 0.08, green: 0.28, blue: 0.22), Color(red: 0.05, green: 0.20, blue: 0.16)]
        case .thriving:
            return [Color(red: 0.05, green: 0.32, blue: 0.18), Color(red: 0.03, green: 0.22, blue: 0.12)]
        }
    }

    var fallbackPhrase: String {
        switch self {
        case .dying:
            return "I... I can barely move... please... just a few steps... :("
        case .weak:
            return "I'm so tired. My energy is fading. Walk with me?"
        case .okay:
            return "I'm holding on! A few more steps would really help me out :)"
        case .happy:
            return "Hey, I'm feeling pretty good today! Keep it up!"
        case .thriving:
            return "I'm ALIVE! Look at me go! You're amazing! :D"
        }
    }

    var systemIconName: String {
        switch self {
        case .dying:    return "heart.slash.fill"
        case .weak:     return "heart.fill"
        case .okay:     return "heart.fill"
        case .happy:    return "heart.fill"
        case .thriving: return "heart.fill"
        }
    }

    var nextMilestone: Int {
        switch self {
        case .dying:    return 1000
        case .weak:     return 5000
        case .okay:     return 7500
        case .happy:    return 10000
        case .thriving: return 10000
        }
    }
}

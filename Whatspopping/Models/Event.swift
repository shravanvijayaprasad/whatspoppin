import Foundation

// MARK: - Event Model
struct Event: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let venueName: String
    let venueAddress: String
    let dateTime: Date
    let imageURL: URL?
    let priceRange: PriceRange?
    let ticketURL: URL?
    let category: EventCategory
    
    struct PriceRange: Codable, Hashable {
        let min: Double
        let max: Double
        let currency: String
        
        var displayString: String {
            if min == max {
                return String(format: "$%.0f", min)
            }
            return String(format: "$%.0f - $%.0f", min, max)
        }
    }
}

// MARK: - Event Category
enum EventCategory: String, Codable, CaseIterable, Identifiable {
    case concert = "Concert"
    case comedy = "Comedy"
    case sports = "Sports"
    case theater = "Theater"
    case festival = "Festival"
    case nightlife = "Nightlife"
    case other = "Other"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .concert: return "music.note"
        case .comedy: return "face.smiling"
        case .sports: return "sportscourt.fill"
        case .theater: return "theatermasks.fill"
        case .festival: return "party.popper.fill"
        case .nightlife: return "moon.stars.fill"
        case .other: return "star.fill"
        }
    }
}

// MARK: - Sample Data
extension Event {
    static let samples: [Event] = [
        Event(
            id: "e1",
            name: "LCD Soundsystem",
            venueName: "Brooklyn Steel",
            venueAddress: "319 Frost St, Brooklyn, NY",
            dateTime: Date().addingTimeInterval(3600 * 5), // 5 hours from now
            imageURL: URL(string: "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800"),
            priceRange: Event.PriceRange(min: 65, max: 95, currency: "USD"),
            ticketURL: URL(string: "https://www.ticketmaster.com"),
            category: .concert
        ),
        Event(
            id: "e2",
            name: "John Mulaney: Everybody's in LA",
            venueName: "Radio City Music Hall",
            venueAddress: "1260 6th Ave, New York, NY",
            dateTime: Date().addingTimeInterval(3600 * 7), // 7 hours from now
            imageURL: URL(string: "https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=800"),
            priceRange: Event.PriceRange(min: 89, max: 250, currency: "USD"),
            ticketURL: URL(string: "https://www.ticketmaster.com"),
            category: .comedy
        ),
        Event(
            id: "e3",
            name: "Brooklyn Nets vs. Miami Heat",
            venueName: "Barclays Center",
            venueAddress: "620 Atlantic Ave, Brooklyn, NY",
            dateTime: Date().addingTimeInterval(3600 * 4), // 4 hours from now
            imageURL: URL(string: "https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800"),
            priceRange: Event.PriceRange(min: 45, max: 350, currency: "USD"),
            ticketURL: URL(string: "https://www.ticketmaster.com"),
            category: .sports
        ),
        Event(
            id: "e4",
            name: "Hamilton",
            venueName: "Richard Rodgers Theatre",
            venueAddress: "226 W 46th St, New York, NY",
            dateTime: Date().addingTimeInterval(3600 * 6), // 6 hours from now
            imageURL: URL(string: "https://images.unsplash.com/photo-1503095396549-807759245b35?w=800"),
            priceRange: Event.PriceRange(min: 179, max: 699, currency: "USD"),
            ticketURL: URL(string: "https://www.ticketmaster.com"),
            category: .theater
        )
    ]
}

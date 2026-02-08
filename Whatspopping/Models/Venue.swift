import Foundation
import CoreLocation

// MARK: - Venue Model
struct Venue: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let category: VenueCategory
    let rating: Double?
    let reviewCount: Int
    let priceLevel: PriceLevel?
    let distance: Double // in miles
    let imageURL: URL?
    let coordinates: Coordinates
    let address: String
    let isOpen: Bool?
    let phone: String?
    
    struct Coordinates: Codable, Hashable {
        let latitude: Double
        let longitude: Double
        
        var clLocation: CLLocationCoordinate2D {
            CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
    }
}

// MARK: - Venue Category
enum VenueCategory: String, Codable, CaseIterable, Identifiable {
    case bars = "Bars"
    case clubs = "Clubs"
    case restaurants = "Restaurants"
    case liveMusic = "Live Music"
    case coffee = "Coffee"
    case rooftops = "Rooftops"
    case lounges = "Lounges"
    case all = "All"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .bars: return "wineglass.fill"
        case .clubs: return "figure.dance"
        case .restaurants: return "fork.knife"
        case .liveMusic: return "music.mic"
        case .coffee: return "cup.and.saucer.fill"
        case .rooftops: return "building.2.fill"
        case .lounges: return "sofa.fill"
        case .all: return "sparkles"
        }
    }
    
    var yelpAlias: String {
        switch self {
        case .bars: return "bars"
        case .clubs: return "danceclubs"
        case .restaurants: return "restaurants"
        case .liveMusic: return "musicvenues"
        case .coffee: return "coffee"
        case .rooftops: return "rooftopbars"
        case .lounges: return "lounges"
        case .all: return "nightlife"
        }
    }
    
    var color: String {
        switch self {
        case .bars: return "purple"
        case .clubs: return "pink"
        case .restaurants: return "orange"
        case .liveMusic: return "red"
        case .coffee: return "brown"
        case .rooftops: return "blue"
        case .lounges: return "indigo"
        case .all: return "gray"
        }
    }
}

// MARK: - Price Level
enum PriceLevel: String, Codable {
    case cheap = "$"
    case moderate = "$$"
    case expensive = "$$$"
    case veryExpensive = "$$$$"
    
    init?(from string: String?) {
        guard let string = string else { return nil }
        switch string.count {
        case 1: self = .cheap
        case 2: self = .moderate
        case 3: self = .expensive
        case 4: self = .veryExpensive
        default: return nil
        }
    }
}

// MARK: - Sample Data
extension Venue {
    static let samples: [Venue] = [
        Venue(
            id: "1",
            name: "The Rooftop at Pier 17",
            category: .rooftops,
            rating: 4.5,
            reviewCount: 342,
            priceLevel: .expensive,
            distance: 0.8,
            imageURL: URL(string: "https://images.unsplash.com/photo-1566417713940-fe7c737a9ef2?w=800"),
            coordinates: Coordinates(latitude: 40.7061, longitude: -74.0033),
            address: "89 South St, New York, NY",
            isOpen: true,
            phone: "+1 212-555-0101"
        ),
        Venue(
            id: "2",
            name: "Bemelmans Bar",
            category: .lounges,
            rating: 4.8,
            reviewCount: 567,
            priceLevel: .veryExpensive,
            distance: 1.2,
            imageURL: URL(string: "https://images.unsplash.com/photo-1572116469696-31de0f17cc34?w=800"),
            coordinates: Coordinates(latitude: 40.7736, longitude: -73.9632),
            address: "35 E 76th St, New York, NY",
            isOpen: true,
            phone: "+1 212-555-0102"
        ),
        Venue(
            id: "3",
            name: "Le Bain",
            category: .clubs,
            rating: 4.2,
            reviewCount: 892,
            priceLevel: .expensive,
            distance: 0.5,
            imageURL: URL(string: "https://images.unsplash.com/photo-1566737236500-c8ac43014a67?w=800"),
            coordinates: Coordinates(latitude: 40.7408, longitude: -74.0086),
            address: "848 Washington St, New York, NY",
            isOpen: true,
            phone: "+1 212-555-0103"
        ),
        Venue(
            id: "4",
            name: "Dante",
            category: .bars,
            rating: 4.6,
            reviewCount: 1204,
            priceLevel: .moderate,
            distance: 0.3,
            imageURL: URL(string: "https://images.unsplash.com/photo-1543007630-9710e4a00a20?w=800"),
            coordinates: Coordinates(latitude: 40.7299, longitude: -74.0000),
            address: "79 MacDougal St, New York, NY",
            isOpen: true,
            phone: "+1 212-555-0104"
        ),
        Venue(
            id: "5",
            name: "Blue Note Jazz Club",
            category: .liveMusic,
            rating: 4.7,
            reviewCount: 2103,
            priceLevel: .expensive,
            distance: 0.4,
            imageURL: URL(string: "https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?w=800"),
            coordinates: Coordinates(latitude: 40.7303, longitude: -74.0005),
            address: "131 W 3rd St, New York, NY",
            isOpen: true,
            phone: "+1 212-555-0105"
        )
    ]
}

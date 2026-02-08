import Foundation
import CoreLocation

// MARK: - API Configuration
enum APIConfig {
    static var yelpAPIKey: String {
        Bundle.main.object(forInfoDictionaryKey: "YELP_API_KEY") as? String ?? "YOUR_YELP_API_KEY"
    }
    
    static var ticketmasterAPIKey: String {
        Bundle.main.object(forInfoDictionaryKey: "TICKETMASTER_API_KEY") as? String ?? "YOUR_TICKETMASTER_API_KEY"
    }
    
    static var googlePlacesAPIKey: String {
        Bundle.main.object(forInfoDictionaryKey: "GOOGLE_PLACES_API_KEY") as? String ?? "YOUR_GOOGLE_PLACES_API_KEY"
    }
}

// MARK: - Yelp Service
actor YelpService {
    private let baseURL = "https://api.yelp.com/v3"
    
    func searchVenues(
        near coordinate: CLLocationCoordinate2D,
        category: VenueCategory = .all,
        limit: Int = 20
    ) async throws -> [Venue] {
        var components = URLComponents(string: "\(baseURL)/businesses/search")!
        
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(coordinate.latitude)),
            URLQueryItem(name: "longitude", value: String(coordinate.longitude)),
            URLQueryItem(name: "categories", value: category.yelpAlias),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "sort_by", value: "rating"),
            URLQueryItem(name: "open_now", value: "true")
        ]
        
        var request = URLRequest(url: components.url!)
        request.setValue("Bearer \(APIConfig.yelpAPIKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.requestFailed
        }
        
        let yelpResponse = try JSONDecoder().decode(YelpSearchResponse.self, from: data)
        return yelpResponse.businesses.map { $0.toVenue(category: category) }
    }
}

// MARK: - Yelp API Response Models
struct YelpSearchResponse: Codable {
    let businesses: [YelpBusiness]
}

struct YelpBusiness: Codable {
    let id: String
    let name: String
    let rating: Double?
    let reviewCount: Int?
    let price: String?
    let distance: Double?
    let imageUrl: String?
    let coordinates: YelpCoordinates
    let location: YelpLocation
    let phone: String?
    let isClosed: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id, name, rating, price, distance, coordinates, location, phone
        case reviewCount = "review_count"
        case imageUrl = "image_url"
        case isClosed = "is_closed"
    }
    
    func toVenue(category: VenueCategory) -> Venue {
        Venue(
            id: id,
            name: name,
            category: category == .all ? .bars : category,
            rating: rating,
            reviewCount: reviewCount ?? 0,
            priceLevel: PriceLevel(from: price),
            distance: (distance ?? 0) / 1609.34, // Convert meters to miles
            imageURL: imageUrl.flatMap { URL(string: $0) },
            coordinates: Venue.Coordinates(
                latitude: coordinates.latitude,
                longitude: coordinates.longitude
            ),
            address: location.displayAddress.joined(separator: ", "),
            isOpen: !(isClosed ?? false),
            phone: phone
        )
    }
}

struct YelpCoordinates: Codable {
    let latitude: Double
    let longitude: Double
}

struct YelpLocation: Codable {
    let displayAddress: [String]
    
    enum CodingKeys: String, CodingKey {
        case displayAddress = "display_address"
    }
}

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case requestFailed
    case invalidResponse
    case decodingFailed
    case noAPIKey
    
    var errorDescription: String? {
        switch self {
        case .requestFailed:
            return "Request failed. Please try again."
        case .invalidResponse:
            return "Invalid response from server."
        case .decodingFailed:
            return "Unable to parse response."
        case .noAPIKey:
            return "API key not configured."
        }
    }
}

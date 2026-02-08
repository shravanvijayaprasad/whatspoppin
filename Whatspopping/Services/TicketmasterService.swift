import Foundation
import CoreLocation

// MARK: - Ticketmaster Service
actor TicketmasterService {
    private let baseURL = "https://app.ticketmaster.com/discovery/v2"
    
    func searchEvents(
        near coordinate: CLLocationCoordinate2D,
        radius: Int = 25,
        limit: Int = 20
    ) async throws -> [Event] {
        var components = URLComponents(string: "\(baseURL)/events.json")!
        
        let dateFormatter = ISO8601DateFormatter()
        let startDateTime = dateFormatter.string(from: Date())
        let endDateTime = dateFormatter.string(from: Calendar.current.date(byAdding: .day, value: 1, to: Date())!)
        
        components.queryItems = [
            URLQueryItem(name: "apikey", value: APIConfig.ticketmasterAPIKey),
            URLQueryItem(name: "geoPoint", value: "\(coordinate.latitude),\(coordinate.longitude)"),
            URLQueryItem(name: "radius", value: String(radius)),
            URLQueryItem(name: "unit", value: "miles"),
            URLQueryItem(name: "size", value: String(limit)),
            URLQueryItem(name: "sort", value: "date,asc"),
            URLQueryItem(name: "startDateTime", value: startDateTime),
            URLQueryItem(name: "endDateTime", value: endDateTime)
        ]
        
        var request = URLRequest(url: components.url!)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.requestFailed
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let tmResponse = try decoder.decode(TicketmasterResponse.self, from: data)
        return tmResponse._embedded?.events.map { $0.toEvent() } ?? []
    }
}

// MARK: - Ticketmaster API Response Models
struct TicketmasterResponse: Codable {
    let _embedded: TicketmasterEmbedded?
}

struct TicketmasterEmbedded: Codable {
    let events: [TicketmasterEvent]
}

struct TicketmasterEvent: Codable {
    let id: String
    let name: String
    let dates: TicketmasterDates
    let images: [TicketmasterImage]?
    let priceRanges: [TicketmasterPriceRange]?
    let url: String?
    let classifications: [TicketmasterClassification]?
    let _embedded: TicketmasterEventEmbedded?
    
    func toEvent() -> Event {
        let venue = _embedded?.venues?.first
        let classification = classifications?.first?.segment?.name ?? "Other"
        
        return Event(
            id: id,
            name: name,
            venueName: venue?.name ?? "TBA",
            venueAddress: [venue?.address?.line1, venue?.city?.name, venue?.state?.stateCode]
                .compactMap { $0 }
                .joined(separator: ", "),
            dateTime: dates.start?.dateTime ?? Date(),
            imageURL: images?.first.flatMap { URL(string: $0.url) },
            priceRange: priceRanges?.first.map {
                Event.PriceRange(min: $0.min, max: $0.max, currency: $0.currency)
            },
            ticketURL: url.flatMap { URL(string: $0) },
            category: EventCategory(from: classification)
        )
    }
}

struct TicketmasterDates: Codable {
    let start: TicketmasterStart?
}

struct TicketmasterStart: Codable {
    let dateTime: Date?
    let localDate: String?
    let localTime: String?
}

struct TicketmasterImage: Codable {
    let url: String
    let width: Int?
    let height: Int?
}

struct TicketmasterPriceRange: Codable {
    let min: Double
    let max: Double
    let currency: String
}

struct TicketmasterClassification: Codable {
    let segment: TicketmasterSegment?
}

struct TicketmasterSegment: Codable {
    let name: String?
}

struct TicketmasterEventEmbedded: Codable {
    let venues: [TicketmasterVenue]?
}

struct TicketmasterVenue: Codable {
    let name: String?
    let address: TicketmasterAddress?
    let city: TicketmasterCity?
    let state: TicketmasterState?
}

struct TicketmasterAddress: Codable {
    let line1: String?
}

struct TicketmasterCity: Codable {
    let name: String?
}

struct TicketmasterState: Codable {
    let stateCode: String?
}

// MARK: - Helper Extension
extension EventCategory {
    init(from string: String) {
        switch string.lowercased() {
        case "music": self = .concert
        case "comedy": self = .comedy
        case "sports": self = .sports
        case "arts & theatre", "theatre": self = .theater
        case "festival": self = .festival
        default: self = .other
        }
    }
}

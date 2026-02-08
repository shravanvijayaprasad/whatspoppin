import SwiftUI
import CoreLocation

@MainActor
class FeedViewModel: ObservableObject {
    @Published var venues: [Venue] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let yelpService = YelpService()
    
    func loadVenues(coordinate: CLLocationCoordinate2D, category: VenueCategory) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Try to fetch from API
            let fetchedVenues = try await yelpService.searchVenues(
                near: coordinate,
                category: category
            )
            venues = fetchedVenues
        } catch {
            // Fall back to sample data for demo
            print("API Error: \(error.localizedDescription). Using sample data.")
            venues = category == .all 
                ? Venue.samples 
                : Venue.samples.filter { $0.category == category }
        }
        
        isLoading = false
    }
    
    func refresh(coordinate: CLLocationCoordinate2D, category: VenueCategory) async {
        await loadVenues(coordinate: coordinate, category: category)
    }
}

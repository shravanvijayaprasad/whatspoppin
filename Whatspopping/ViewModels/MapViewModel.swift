import SwiftUI
import MapKit
import CoreLocation

@MainActor
class MapViewModel: ObservableObject {
    @Published var venues: [Venue] = []
    @Published var cameraPosition: MapCameraPosition = .automatic
    @Published var isLoading = false
    
    private let yelpService = YelpService()
    
    func loadVenues(coordinate: CLLocationCoordinate2D) async {
        isLoading = true
        
        // Set initial camera position
        cameraPosition = .region(MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        ))
        
        do {
            venues = try await yelpService.searchVenues(near: coordinate)
        } catch {
            // Use sample data as fallback
            venues = Venue.samples
        }
        
        isLoading = false
    }
    
    func recenter(to coordinate: CLLocationCoordinate2D) {
        cameraPosition = .region(MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
        ))
    }
}

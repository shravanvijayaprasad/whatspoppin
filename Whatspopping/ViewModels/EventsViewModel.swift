import SwiftUI
import CoreLocation

@MainActor
class EventsViewModel: ObservableObject {
    @Published var events: [Event] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let ticketmasterService = TicketmasterService()
    
    func loadEvents(coordinate: CLLocationCoordinate2D) async {
        isLoading = true
        errorMessage = nil
        
        do {
            events = try await ticketmasterService.searchEvents(near: coordinate)
        } catch {
            // Use sample data as fallback
            print("Ticketmaster API Error: \(error.localizedDescription). Using sample data.")
            events = Event.samples
        }
        
        isLoading = false
    }
    
    func refresh(coordinate: CLLocationCoordinate2D) async {
        await loadEvents(coordinate: coordinate)
    }
}

import SwiftUI
import MapKit

struct MapTabView: View {
    @EnvironmentObject var locationManager: LocationManager
    @StateObject private var viewModel = MapViewModel()
    @State private var selectedVenue: Venue?
    @State private var showDetail = false
    
    var body: some View {
        ZStack {
            // Map
            Map(position: $viewModel.cameraPosition, selection: $selectedVenue) {
                // User location
                UserAnnotation()
                
                // Venue markers
                ForEach(viewModel.venues) { venue in
                    Annotation(
                        venue.name,
                        coordinate: venue.coordinates.clLocation,
                        anchor: .bottom
                    ) {
                        VenueMarker(venue: venue, isSelected: selectedVenue?.id == venue.id)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedVenue = venue
                                }
                            }
                    }
                    .tag(venue)
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .ignoresSafeArea()
            
            // Venue preview card
            if let venue = selectedVenue {
                VStack {
                    Spacer()
                    
                    VenuePreviewCard(venue: venue) {
                        showDetail = true
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .animation(.spring(response: 0.4), value: selectedVenue)
            }
            
            // Recenter button
            VStack {
                HStack {
                    Spacer()
                    
                    Button {
                        withAnimation {
                            viewModel.recenter(to: locationManager.coordinatesOrDefault)
                        }
                    } label: {
                        Image(systemName: "location.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.2), radius: 8)
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 60)
                }
                
                Spacer()
            }
        }
        .sheet(item: $selectedVenue) { venue in
            VenueDetailView(venue: venue)
        }
        .task {
            await viewModel.loadVenues(coordinate: locationManager.coordinatesOrDefault)
        }
    }
}

// MARK: - Venue Marker
struct VenueMarker: View {
    let venue: Venue
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(isSelected ? LinearGradient.accent : LinearGradient(colors: [.cardBackground], startPoint: .top, endPoint: .bottom))
                    .frame(width: isSelected ? 50 : 40, height: isSelected ? 50 : 40)
                    .shadow(color: .black.opacity(0.3), radius: 4)
                
                Image(systemName: venue.category.icon)
                    .font(.system(size: isSelected ? 20 : 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            // Pin tail
            Triangle()
                .fill(isSelected ? Color.accentGradientMid : Color.cardBackground)
                .frame(width: 12, height: 8)
                .offset(y: -2)
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - Triangle Shape
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Venue Preview Card
struct VenuePreviewCard: View {
    let venue: Venue
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Image
                AsyncImage(url: venue.imageURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(LinearGradient.accent.opacity(0.3))
                        .overlay(
                            Image(systemName: venue.category.icon)
                                .foregroundColor(.white.opacity(0.5))
                        )
                }
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(venue.name)
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        if let rating = venue.rating {
                            HStack(spacing: 2) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text(String(format: "%.1f", rating))
                            }
                            .font(.caption)
                        }
                        
                        Text("•")
                            .foregroundColor(.textTertiary)
                        
                        Text(venue.distance.distanceString)
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    
                    Text("Tap for details")
                        .font(.caption)
                        .foregroundColor(.accentGradientMid)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.textTertiary)
            }
            .padding(16)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MapTabView()
        .environmentObject(LocationManager())
}

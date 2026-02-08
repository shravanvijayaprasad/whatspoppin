import SwiftUI
import MapKit

struct VenueDetailView: View {
    let venue: Venue
    @State private var isSaved = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Background
            Color.surfaceBackground
                .ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    // Hero image
                    heroImageSection
                    
                    // Content
                    VStack(alignment: .leading, spacing: 24) {
                        // Header info
                        headerSection
                        
                        Divider()
                            .background(Color.white.opacity(0.1))
                        
                        // Quick info
                        quickInfoSection
                        
                        Divider()
                            .background(Color.white.opacity(0.1))
                        
                        // Map preview
                        mapSection
                        
                        // Action buttons
                        actionButtonsSection
                    }
                    .padding(20)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        isSaved.toggle()
                    }
                } label: {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isSaved ? LinearGradient.accent : LinearGradient(colors: [.white], startPoint: .top, endPoint: .bottom))
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
            }
        }
    }
    
    // MARK: - Hero Image
    private var heroImageSection: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: venue.imageURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(LinearGradient.accent.opacity(0.3))
                    .overlay(
                        Image(systemName: venue.category.icon)
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                    )
            }
            .frame(height: 300)
            .clipped()
            
            // Gradient overlay
            LinearGradient(
                colors: [.clear, Color.surfaceBackground],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 150)
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Category badge
            HStack(spacing: 6) {
                Image(systemName: venue.category.icon)
                Text(venue.category.rawValue)
            }
            .font(.caption.bold())
            .foregroundStyle(Color.accentGradientMid)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.accentGradientMid.opacity(0.2))
            .clipShape(Capsule())
            
            // Name
            Text(venue.name)
                .font(.title.bold())
                .foregroundColor(.textPrimary)
            
            // Rating
            if let rating = venue.rating {
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        ForEach(0..<5) { index in
                            Image(systemName: index < Int(rating) ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                        }
                    }
                    
                    Text(String(format: "%.1f", rating))
                        .font(.headline)
                    
                    Text("(\(venue.reviewCount) reviews)")
                        .foregroundColor(.textSecondary)
                }
                .font(.subheadline)
            }
        }
    }
    
    // MARK: - Quick Info
    private var quickInfoSection: some View {
        HStack(spacing: 20) {
            // Open status
            if let isOpen = venue.isOpen {
                QuickInfoItem(
                    icon: "clock.fill",
                    title: isOpen ? "Open Now" : "Closed",
                    color: isOpen ? .green : .red
                )
            }
            
            // Distance
            QuickInfoItem(
                icon: "location.fill",
                title: venue.distance.distanceString,
                color: Color.accentGradientMid
            )
            
            // Price
            if let price = venue.priceLevel {
                QuickInfoItem(
                    icon: "dollarsign.circle.fill",
                    title: price.rawValue,
                    color: .accentGradientEnd
                )
            }
        }
    }
    
    // MARK: - Map Section
    private var mapSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location")
                .font(.headline)
                .foregroundColor(.textPrimary)
            
            Map(initialPosition: .region(MKCoordinateRegion(
                center: venue.coordinates.clLocation,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            ))) {
                Marker(venue.name, coordinate: venue.coordinates.clLocation)
                    .tint(Color.accentGradientMid)
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .allowsHitTesting(false)
            
            // Address
            HStack {
                Image(systemName: "mappin.circle.fill")
                    .foregroundStyle(Color.accentGradientMid)
                Text(venue.address)
                    .foregroundColor(.textSecondary)
            }
            .font(.subheadline)
        }
    }
    
    // MARK: - Action Buttons
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            // Instagram "Live" button
            Button {
                openInstagram()
            } label: {
                HStack {
                    Image(systemName: "camera.aperture")
                        .resizable()
                        .frame(width: 20, height: 20)
                    Text("See what's poppin on IG")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.51, green: 0.23, blue: 0.84), Color(red: 0.98, green: 0.18, blue: 0.45), Color(red: 1.0, green: 0.73, blue: 0.23)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            
            // Directions button
            Button {
                openMaps()
            } label: {
                HStack {
                    Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                    Text("Get Directions")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(LinearGradient.accent)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            
            // Call button
            if let phone = venue.phone, !phone.isEmpty {
                Button {
                    callVenue(phone)
                } label: {
                    HStack {
                        Image(systemName: "phone.fill")
                        Text("Call Venue")
                    }
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                }
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 40)
    }
    
    // MARK: - Actions
    private func openInstagram() {
        // Create an Instagram search URL for the venue name
        let query = venue.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let appURL = URL(string: "instagram://tag?name=\(query.replacingOccurrences(of: " ", with: ""))")!
        let webURL = URL(string: "https://www.instagram.com/explore/tags/\(query.replacingOccurrences(of: " ", with: ""))/")!
        
        if UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
        } else {
            UIApplication.shared.open(webURL)
        }
    }
    
    private func openMaps() {
        let coordinate = venue.coordinates.clLocation
        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = venue.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault
        ])
    }
    
    private func callVenue(_ phone: String) {
        let cleaned = phone.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)
        if let url = URL(string: "tel://\(cleaned)") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Quick Info Item
struct QuickInfoItem: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption.bold())
                .foregroundColor(.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        VenueDetailView(venue: Venue.samples[0])
    }
}

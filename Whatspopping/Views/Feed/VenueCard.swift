import SwiftUI

struct VenueCard: View {
    let venue: Venue
    @State private var isImageLoaded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image section
            ZStack(alignment: .topTrailing) {
                // Venue image
                AsyncImage(url: venue.imageURL) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.cardBackground)
                            .overlay(
                                ProgressView()
                                    .tint(.white)
                            )
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .onAppear { isImageLoaded = true }
                    case .failure:
                        Rectangle()
                            .fill(LinearGradient.accent.opacity(0.3))
                            .overlay(
                                Image(systemName: venue.category.icon)
                                    .font(.system(size: 40))
                                    .foregroundColor(.white.opacity(0.5))
                            )
                    @unknown default:
                        Rectangle()
                            .fill(Color.cardBackground)
                    }
                }
                .frame(height: 160)
                .clipped()
                
                // Open/Closed badge
                if let isOpen = venue.isOpen {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(isOpen ? Color.green : Color.red)
                            .frame(width: 6, height: 6)
                        Text(isOpen ? "Open" : "Closed")
                            .font(.caption2.bold())
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .padding(12)
                }
            }
            
            // Info section
            VStack(alignment: .leading, spacing: 8) {
                // Category & Distance
                HStack {
                    Label(venue.category.rawValue, systemImage: venue.category.icon)
                        .font(.caption.bold())
                        .foregroundColor(.accentGradientMid)
                    
                    Spacer()
                    
                    Text(venue.distance.distanceString)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                
                // Name
                Text(venue.name)
                    .font(.title3.bold())
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                // Rating & Price
                HStack(spacing: 16) {
                    if let rating = venue.rating {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text(String(format: "%.1f", rating))
                                .fontWeight(.semibold)
                            Text("(\(venue.reviewCount))")
                                .foregroundColor(.textTertiary)
                        }
                        .font(.subheadline)
                    }
                    
                    if let price = venue.priceLevel {
                        Text(price.rawValue)
                            .font(.subheadline.bold())
                            .foregroundColor(.accentGradientEnd)
                    }
                    
                    Spacer()
                }
            }
            .padding(16)
        }
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    VenueCard(venue: Venue.samples[0])
        .padding()
        .background(Color.surfaceBackground)
}

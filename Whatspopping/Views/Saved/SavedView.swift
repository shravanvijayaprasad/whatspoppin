import SwiftUI
import SwiftData

struct SavedView: View {
    @State private var savedVenues: [Venue] = []
    @State private var savedEvents: [Event] = []
    @State private var selectedTab: SavedTab = .venues
    
    enum SavedTab: String, CaseIterable {
        case venues = "Venues"
        case events = "Events"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.surfaceBackground, Color.black],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Header
                    headerView
                    
                    // Tab picker
                    segmentedPicker
                    
                    // Content
                    if selectedTab == .venues {
                        if savedVenues.isEmpty {
                            emptyStateView(
                                icon: "bookmark.slash.fill",
                                title: "No saved venues",
                                subtitle: "Bookmark venues from the feed to save them here"
                            )
                        } else {
                            venueListView
                        }
                    } else {
                        if savedEvents.isEmpty {
                            emptyStateView(
                                icon: "ticket.fill",
                                title: "No saved events",
                                subtitle: "Save events to keep track of them here"
                            )
                        } else {
                            eventListView
                        }
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            // Load sample saved data for demo
            savedVenues = Array(Venue.samples.prefix(2))
            savedEvents = Array(Event.samples.prefix(1))
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("💾")
                    .font(.system(size: 32))
                Text("Saved")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.accent)
            }
            
            Text("Your bookmarked spots & events")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    // MARK: - Segmented Picker
    private var segmentedPicker: some View {
        HStack(spacing: 0) {
            ForEach(SavedTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.subheadline.bold())
                        .foregroundColor(selectedTab == tab ? .white : .textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedTab == tab 
                                ? LinearGradient.accent 
                                : LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom)
                        )
                }
            }
        }
        .background(Color.cardBackground)
        .clipShape(Capsule())
        .padding(.horizontal, 20)
    }
    
    // MARK: - Venue List
    private var venueListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(savedVenues) { venue in
                    NavigationLink(destination: VenueDetailView(venue: venue)) {
                        SavedVenueRow(venue: venue) {
                            withAnimation {
                                savedVenues.removeAll { $0.id == venue.id }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }
    
    // MARK: - Event List
    private var eventListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(savedEvents) { event in
                    SavedEventRow(event: event) {
                        withAnimation {
                            savedEvents.removeAll { $0.id == event.id }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }
    
    // MARK: - Empty State
    private func emptyStateView(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundStyle(LinearGradient.accent)
            
            Text(title)
                .font(.title2.bold())
                .foregroundColor(.textPrimary)
            
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Saved Venue Row
struct SavedVenueRow: View {
    let venue: Venue
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: venue.imageURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(LinearGradient.accent.opacity(0.3))
            }
            .frame(width: 60, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(venue.name)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                HStack {
                    if let rating = venue.rating {
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text(String(format: "%.1f", rating))
                        }
                        .font(.caption)
                    }
                    
                    Text(venue.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "bookmark.fill")
                    .foregroundStyle(LinearGradient.accent)
            }
        }
        .padding(12)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Saved Event Row
struct SavedEventRow: View {
    let event: Event
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: event.imageURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(LinearGradient.accent.opacity(0.3))
            }
            .frame(width: 60, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.name)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                HStack {
                    Text(event.dateTime.shortDateString)
                    Text("•")
                    Text(event.dateTime.timeString)
                }
                .font(.caption)
                .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "bookmark.fill")
                    .foregroundStyle(LinearGradient.accent)
            }
        }
        .padding(12)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    SavedView()
}

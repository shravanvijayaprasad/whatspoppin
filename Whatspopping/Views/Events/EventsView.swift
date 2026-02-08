import SwiftUI

struct EventsView: View {
    @EnvironmentObject var locationManager: LocationManager
    @StateObject private var viewModel = EventsViewModel()
    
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
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header
                        headerView
                        
                        // Events content
                        ZStack {
                            if viewModel.isLoading && viewModel.events.isEmpty {
                                loadingView
                            } else if viewModel.events.isEmpty && !viewModel.isLoading {
                                emptyStateView
                            } else {
                                eventListView
                            }
                        }
                        .animation(.easeInOut, value: viewModel.isLoading)
                    }
                    .padding(.bottom, 100)
                }
                .refreshable {
                    await viewModel.refresh(coordinate: locationManager.coordinatesOrDefault)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: Event.self) { event in
                // For now, events open Ticketmaster URLs directly in EventCard, 
                // but we keep navigationDestination for consistency if we add detail views
                Text(event.name) 
            }
        }
        .task {
            await viewModel.loadEvents(coordinate: locationManager.coordinatesOrDefault)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("🎫")
                    .font(.system(size: 32))
                Text("Tonight's Events")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.accent)
            }
            
            Text("Concerts, shows & more near you")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    // MARK: - Event List
    private var eventListView: some View {
        LazyVStack(spacing: 16) {
            ForEach(viewModel.events) { event in
                EventCard(event: event)
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.cardBackground)
                    .frame(height: 140)
                    .shimmer()
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundStyle(LinearGradient.accent)
            
            Text("No events tonight")
                .font(.title2.bold())
                .foregroundColor(.textPrimary)
            
            Text("Check back later or explore venues instead")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
    }
}

// MARK: - Event Card
struct EventCard: View {
    let event: Event
    
    var body: some View {
        HStack(spacing: 16) {
            // Image
            AsyncImage(url: event.imageURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(LinearGradient.accent.opacity(0.3))
                    .overlay(
                        Image(systemName: event.category.icon)
                            .font(.title)
                            .foregroundColor(.white.opacity(0.5))
                    )
            }
            .frame(width: 100, height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            // Info
            VStack(alignment: .leading, spacing: 8) {
                // Category badge
                HStack(spacing: 4) {
                    Image(systemName: event.category.icon)
                    Text(event.category.rawValue)
                }
                .font(.caption.bold())
                .foregroundColor(.accentGradientMid)
                
                // Name
                Text(event.name)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                    .lineLimit(2)
                
                // Venue
                Text(event.venueName)
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
                
                // Time & Price
                HStack {
                    Label(event.dateTime.timeString, systemImage: "clock.fill")
                        .font(.caption)
                        .foregroundColor(.textTertiary)
                    
                    Spacer()
                    
                    if let priceRange = event.priceRange {
                        Text(priceRange.displayString)
                            .font(.caption.bold())
                            .foregroundColor(.accentGradientEnd)
                    }
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .onTapGesture {
            if let url = event.ticketURL {
                UIApplication.shared.open(url)
            }
        }
    }
}

#Preview {
    EventsView()
        .environmentObject(LocationManager())
}

import SwiftUI

struct FeedView: View {
    @EnvironmentObject var locationManager: LocationManager
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedCategory: VenueCategory = .all
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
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
                        
                        // Category filter
                        categoryFilterView
                        
                        // Content
                        ZStack {
                            if viewModel.isLoading && viewModel.venues.isEmpty {
                                loadingView
                            } else if viewModel.venues.isEmpty && !viewModel.isLoading {
                                emptyStateView
                            } else {
                                venueListView
                            }
                        }
                        .animation(.easeInOut, value: viewModel.isLoading)
                    }
                    .padding(.bottom, 100)
                }
                .refreshable {
                    await viewModel.refresh(
                        coordinate: locationManager.coordinatesOrDefault,
                        category: selectedCategory
                    )
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: Venue.self) { venue in
                VenueDetailView(venue: venue)
            }
        }
        .task {
            await viewModel.loadVenues(
                coordinate: locationManager.coordinatesOrDefault,
                category: selectedCategory
            )
        }
        .onChange(of: selectedCategory) { _, newCategory in
            Task {
                await viewModel.loadVenues(
                    coordinate: locationManager.coordinatesOrDefault,
                    category: newCategory
                )
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("🔥")
                    .font(.system(size: 32))
                Text("What's Poppin")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.accent)
            }
            
            Text("Tonight in your area")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    // MARK: - Category Filter
    private var categoryFilterView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(VenueCategory.allCases) { category in
                    CategoryPill(
                        category: category,
                        isSelected: selectedCategory == category
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedCategory = category
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Venue List
    private var venueListView: some View {
        LazyVStack(spacing: 16) {
            ForEach(viewModel.venues) { venue in
                NavigationLink(value: venue) {
                    VenueCard(venue: venue)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .opacity(viewModel.isLoading ? 0.6 : 1.0)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.cardBackground)
                    .frame(height: 240)
                    .shimmer()
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 60))
                .foregroundStyle(LinearGradient.accent)
            
            Text("Nothing poppin' yet")
                .font(.title2.bold())
                .foregroundColor(.textPrimary)
            
            Text("Check back later or try a different category")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
    }
}

// MARK: - Category Pill
struct CategoryPill: View {
    let category: VenueCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 12, weight: .semibold))
                
                Text(category.rawValue)
                    .font(.system(size: 13, weight: .semibold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Group {
                    if isSelected {
                        LinearGradient.accent
                    } else {
                        Color.cardBackground
                    }
                }
            )
            .foregroundColor(isSelected ? .white : .textSecondary)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

#Preview {
    FeedView()
        .environmentObject(LocationManager())
}

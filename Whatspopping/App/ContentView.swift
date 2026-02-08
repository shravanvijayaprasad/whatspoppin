import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .feed
    
    enum Tab: String, CaseIterable {
        case feed = "flame.fill"
        case map = "map.fill"
        case events = "ticket.fill"
        case saved = "bookmark.fill"
        
        var title: String {
            switch self {
            case .feed: return "Hot"
            case .map: return "Map"
            case .events: return "Events"
            case .saved: return "Saved"
            }
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            FeedView()
                .tabItem {
                    Image(systemName: Tab.feed.rawValue)
                    Text(Tab.feed.title)
                }
                .tag(Tab.feed)
            
            MapTabView()
                .tabItem {
                    Image(systemName: Tab.map.rawValue)
                    Text(Tab.map.title)
                }
                .tag(Tab.map)
            
            EventsView()
                .tabItem {
                    Image(systemName: Tab.events.rawValue)
                    Text(Tab.events.title)
                }
                .tag(Tab.events)
            
            SavedView()
                .tabItem {
                    Image(systemName: Tab.saved.rawValue)
                    Text(Tab.saved.title)
                }
                .tag(Tab.saved)
        }
        .tint(Color.accentGradientEnd)
    }
}

#Preview {
    ContentView()
        .environmentObject(LocationManager())
}

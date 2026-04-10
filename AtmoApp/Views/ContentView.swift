import SwiftUI

struct ContentView: View {
    @StateObject private var settings = AppSettings()
    @StateObject private var session = SessionManager()
    @StateObject private var viewModel = AppViewModel()

    private func titleFor(_ key: String) -> String {
        switch (key, settings.language) {
        case ("Today", .english): return "Today"
        case ("Today", .french):  return "Aujourd’hui"
        case ("Calendar", .english): return "Calendar"
        case ("Calendar", .french):  return "Calendrier"
        case ("Clients", .english): return "Clients"
        case ("Clients", .french):  return "Clients"
        case ("Add", .english): return "Add"
        case ("Add", .french):  return "Ajouter"
        case ("Settings", .english): return "Settings"
        case ("Settings", .french):  return "Réglages"
        default: return key
        }
    }

    var body: some View {
        Group {
            if session.isLoggedIn {
                TabView {
                    TodayView()
                        .tabItem { Label(titleFor("Today"), systemImage: "sun.max") }

                    CalendarView()
                        .tabItem { Label(titleFor("Calendar"), systemImage: "calendar") }

                    ClientsView()
                        .tabItem { Label(titleFor("Clients"), systemImage: "person.3") }

                    AddView()
                        .tabItem { Label(titleFor("Add"), systemImage: "plus.circle") }

                    SettingsView()
                        .tabItem { Label(titleFor("Settings"), systemImage: "gearshape") }
                }
                .tint(.blue)
                .preferredColorScheme(.dark)
            } else {
                LoginView()
                    .preferredColorScheme(.dark)
            }
        }
        .environmentObject(settings)
        .environmentObject(session)
        .environmentObject(viewModel)
        .task(id: session.token) {
            guard let token = session.token else { return }

            await viewModel.loadData(token: token)

            if let error = viewModel.errorMessage {
                let lower = error.lowercased()

                if lower.contains("invalid token")
                    || lower.contains("no token provided")
                    || lower.contains("access denied")
                    || lower.contains("unauthorized")
                    || lower.contains("forbidden") {
                    session.logout()
                }
            }
        }
    }
}

private struct CalendarTabPlaceholder: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        NavigationStack {
            Text(settings.language == .english ? "Calendar coming soon" : "Calendrier bientôt disponible")
                .foregroundStyle(.secondary)
                .navigationTitle(settings.language == .english ? "Calendar" : "Calendrier")
        }
    }
}


#Preview("Logged In App") {
    ContentViewPreviewWrapper()
}

private struct ContentViewPreviewWrapper: View {
    @StateObject private var settings = AppSettings()
    @StateObject private var session = SessionManager(token: "preview_token")
    @StateObject private var viewModel = AppViewModel.preview

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max") }

            CalendarView()
                .tabItem { Label("Calendar", systemImage: "calendar") }

            ClientsView()
                .tabItem { Label("Clients", systemImage: "person.3") }

            AddView()
                .tabItem { Label("Add", systemImage: "plus.circle") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .environmentObject(settings)
        .environmentObject(session)
        .environmentObject(viewModel)
    }
}

import SwiftUI
import Combine

@MainActor
final class SessionManager: ObservableObject {
    @Published var token: String? {
        didSet {
            if let token {
                UserDefaults.standard.set(token, forKey: "auth_token")
            } else {
                UserDefaults.standard.removeObject(forKey: "auth_token")
            }
        }
    }

    init(token: String? = UserDefaults.standard.string(forKey: "auth_token")) {
        self.token = token
    }

    var isLoggedIn: Bool { token != nil }

    func logout() {
        token = nil
    }
}

import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var session: SessionManager
    @State private var lastRegisteredLanguage: Language?

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.07, green: 0.09, blue: 0.14),
                        Color(red: 0.04, green: 0.05, blue: 0.08)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        Color.clear
                            .frame(height: 4)

                        SettingsHeroSection(
                            title: settings.language == .english ? "Settings" : "Réglages",
                            subtitle: settings.language == .english
                                ? "Manage language, account access, and app information."
                                : "Gérez la langue, l’accès au compte et les informations de l’application.",
                            language: settings.language
                        )

                        SettingsSectionCard(title: settings.language == .english ? "Preferences" : "Préférences") {
                            VStack(spacing: 14) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(settings.language == .english ? "Language" : "Langue")
                                            .font(.headline)
                                            .foregroundStyle(.white)

                                        Text(settings.language == .english
                                             ? "Choose the language used in the app."
                                             : "Choisissez la langue utilisée dans l’application.")
                                            .font(.footnote)
                                            .foregroundStyle(.white.opacity(0.68))
                                    }

                                    Spacer()

                                    Image(systemName: "globe")
                                        .foregroundStyle(.blue)
                                        .font(.title3)
                                }

                                Picker("", selection: languageBinding) {
                                    Text("English").tag(Language.english)
                                    Text("Français").tag(Language.french)
                                }
                                .pickerStyle(.segmented)
                                .onChange(of: settings.language) { _, newLanguage in
                                    registerDeviceLanguage(newLanguage)
                                }
                            }
                        }

                        SettingsSectionCard(title: settings.language == .english ? "Account" : "Compte") {
                            VStack(spacing: 14) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(settings.language == .english ? "Session" : "Session")
                                            .font(.headline)
                                            .foregroundStyle(.white)

                                        Text(settings.language == .english
                                             ? "Sign out of the application on this device."
                                             : "Déconnectez-vous de l’application sur cet appareil.")
                                            .font(.footnote)
                                            .foregroundStyle(.white.opacity(0.68))
                                    }

                                    Spacer()

                                    Image(systemName: "person.crop.circle.badge.checkmark")
                                        .foregroundStyle(.green)
                                        .font(.title3)
                                }

                                Button(role: .destructive) {
                                    session.logout()
                                } label: {
                                    HStack {
                                        Image(systemName: "rectangle.portrait.and.arrow.right")
                                        Text(settings.language == .english ? "Log Out" : "Se déconnecter")
                                            .fontWeight(.semibold)
                                        Spacer()
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.red)
                            }
                        }

                        SettingsSectionCard(title: settings.language == .english ? "About" : "À propos") {
                            VStack(spacing: 12) {
                                SettingsInfoRow(
                                    title: settings.language == .english ? "App" : "Application",
                                    value: "AtmoApp"
                                )

                                SettingsInfoRow(
                                    title: settings.language == .english ? "Version" : "Version",
                                    value: appVersionText
                                )
                            }
                        }
                    }
                    .padding(.top, 6)
                    .padding(.bottom, 24)
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Text(settings.language == .english ? "Settings" : "Réglages")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)

                        Text(settings.language == .english ? "Preferences & account" : "Préférences et compte")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.65))
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                lastRegisteredLanguage = settings.language
            }
        }
    }

    private var languageBinding: Binding<Language> {
        Binding(
            get: { settings.language },
            set: { settings.language = $0 }
        )
    }

    private var appVersionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func registerDeviceLanguage(_ language: Language) {
        guard lastRegisteredLanguage != language else { return }
        lastRegisteredLanguage = language

        UIApplication.shared.registerForRemoteNotifications()
    }
}

private struct SettingsHeroSection: View {
    let title: String
    let subtitle: String
    let language: Language

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))

            Divider()
                .overlay(Color.white.opacity(0.10))

            HStack(spacing: 12) {
                SettingsMiniStatCard(
                    value: language == .english ? "EN" : "FR",
                    title: language == .english ? "Language" : "Langue",
                    systemImage: "globe"
                )

                SettingsMiniStatCard(
                    value: "1",
                    title: language == .english ? "Device" : "Appareil",
                    systemImage: "iphone"
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 22)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.14, green: 0.21, blue: 0.35),
                    Color(red: 0.09, green: 0.13, blue: 0.24)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal)
    }
}

private struct SettingsMiniStatCard: View {
    let value: String
    let title: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(.white)

            Text(value)
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.68))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

private struct SettingsSectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)

            content
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .padding(.horizontal)
    }
}

private struct SettingsInfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.white.opacity(0.72))

            Spacer()

            Text(value)
                .foregroundStyle(.white)
                .fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}

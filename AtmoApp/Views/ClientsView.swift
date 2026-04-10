//
//  ClientsView.swift
//  AtmoApp
//
//  Created by Jesse Bourassa on 2026-03-11.
//

import SwiftUI
import Combine

struct ClientsView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var query: String = ""

    private var filtered: [Customer] {
        let base = viewModel.customers.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }

        guard !query.isEmpty else { return base }
        return base.filter { c in
            c.name.localizedCaseInsensitiveContains(query) ||
            c.mainPhone.localizedCaseInsensitiveContains(query) ||
            c.telephone.localizedCaseInsensitiveContains(query) ||
            c.address.localizedCaseInsensitiveContains(query) ||
            c.email.localizedCaseInsensitiveContains(query)
        }
    }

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

                Group {
                    if viewModel.isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                            Text(settings.language == .english ? "Loading clients..." : "Chargement des clients...")
                                .foregroundStyle(.white.opacity(0.72))
                        }
                    } else if let error = viewModel.errorMessage {
                        VStack(spacing: 14) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.orange)

                            Text(error)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 22)
                                .stroke(Color.white.opacity(0.06), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .padding(.horizontal)
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 18) {
                                Color.clear
                                    .frame(height: 4)

                                ClientsHeroSection(
                                    title: settings.language == .english ? "Clients" : "Clients",
                                    subtitle: clientsSubtitle,
                                    totalCount: viewModel.customers.count,
                                    filteredCount: filtered.count,
                                    queryIsActive: !query.isEmpty
                                )

                                HStack {
                                    Text(sectionTitle)
                                        .font(.title2.bold())
                                        .foregroundStyle(.white)

                                    Spacer()

                                    Text("\(filtered.count)")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.white.opacity(0.10))
                                        .clipShape(Capsule())
                                }
                                .padding(.horizontal)

                                if filtered.isEmpty {
                                    ContentUnavailableView(
                                        settings.language == .english ? "No clients found" : "Aucun client trouvé",
                                        systemImage: "person.crop.circle.badge.exclamationmark",
                                        description: Text(emptyStateMessage)
                                    )
                                    .foregroundStyle(.white, .secondary)
                                    .padding(.top, 28)
                                } else {
                                    LazyVStack(spacing: 14) {
                                        ForEach(filtered) { client in
                                            NavigationLink(destination: ClientDetailViewReal(client: client)) {
                                                ClientCardView(client: client)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.top, 6)
                            .padding(.bottom, 24)
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Text(settings.language == .english ? "Clients" : "Clients")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)

                        Text(toolbarSubtitle)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.65))
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: settings.language == .english ? "Search clients" : "Rechercher des clients"
            )
        }
    }

    private var toolbarSubtitle: String {
        if settings.language == .french {
            return "\(viewModel.customers.count) au total"
        } else {
            return "\(viewModel.customers.count) total"
        }
    }

    private var clientsSubtitle: String {
        if settings.language == .french {
            return "Retrouvez rapidement les coordonnées, l’adresse et l’équipement de chaque client."
        } else {
            return "Quickly access phone numbers, addresses, and equipment details for every customer."
        }
    }

    private var sectionTitle: String {
        if query.isEmpty {
            return settings.language == .english ? "All Clients" : "Tous les clients"
        } else {
            return settings.language == .english ? "Search Results" : "Résultats de recherche"
        }
    }

    private var emptyStateMessage: String {
        if query.isEmpty {
            return settings.language == .english
                ? "Your customer list is empty right now."
                : "Votre liste de clients est vide pour le moment."
        } else {
            return settings.language == .english
                ? "Try searching by name, phone number, email, or address."
                : "Essayez une recherche par nom, téléphone, courriel ou adresse."
        }
    }
}

private struct ClientsHeroSection: View {
    let title: String
    let subtitle: String
    let totalCount: Int
    let filteredCount: Int
    let queryIsActive: Bool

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
                ClientsMiniStatCard(
                    value: "\(totalCount)",
                    title: "Total",
                    systemImage: "person.3.fill"
                )

                ClientsMiniStatCard(
                    value: "\(filteredCount)",
                    title: queryIsActive ? "Shown" : "Visible",
                    systemImage: "line.3.horizontal.decrease.circle.fill"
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

private struct ClientsMiniStatCard: View {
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

private struct ClientCardView: View {
    let client: Customer

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(client.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)

                    Label(client.mainPhone, systemImage: "phone.fill")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.72))

                    Label(client.address, systemImage: "mappin.and.ellipse")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.68))
                        .lineLimit(2)
                }

                Spacer(minLength: 10)

                VStack(alignment: .trailing, spacing: 10) {
                    EquipmentBadge(count: client.equipment?.count ?? 0)

                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.white.opacity(0.45))
                }
            }

            Divider()
                .overlay(Color.white.opacity(0.08))

            HStack(spacing: 10) {
                ClientInfoPill(systemImage: "envelope.fill", text: client.email)
                ClientInfoPill(systemImage: "person.crop.circle", text: client.role.capitalized)
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

private struct ClientInfoPill: View {
    let systemImage: String
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(text)
                .lineLimit(1)
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(.white.opacity(0.72))
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.06))
        .clipShape(Capsule())
    }
}

private struct EquipmentBadge: View {
    let count: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "wrench.and.screwdriver.fill")
            Text("\(count)")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(count == 0 ? .white.opacity(0.72) : .blue)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background((count == 0 ? Color.white : Color.blue).opacity(0.12))
        .clipShape(Capsule())
    }
}

private struct ClientDetailViewReal: View {
    let client: Customer

    var body: some View {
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

            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(client.name)
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text(client.address)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                    }
                    .padding(.vertical, 6)
                    .listRowBackground(Color.white.opacity(0.08))
                }

                Section("Quick Actions") {
                    if let phoneURL = phoneURL(client.mainPhone) {
                        Link(destination: phoneURL) {
                            Label("Call Main Phone", systemImage: "phone.fill")
                                .foregroundStyle(.white)
                        }
                    }

                    if let emailURL = URL(string: "mailto:\(client.email)") {
                        Link(destination: emailURL) {
                            Label("Send Email", systemImage: "envelope.fill")
                                .foregroundStyle(.white)
                        }
                    }

                    if let mapURL = mapURL(client.address) {
                        Link(destination: mapURL) {
                            Label("Open in Maps", systemImage: "map.fill")
                                .foregroundStyle(.white)
                        }
                    }
                }
                .listRowBackground(Color.white.opacity(0.08))

                Section("Contact") {
                    LabeledContent("Main Phone", value: client.mainPhone)
                    LabeledContent("Telephone", value: client.telephone)
                    LabeledContent("Email", value: client.email)
                    LabeledContent("Address", value: client.address)
                }
                .listRowBackground(Color.white.opacity(0.08))

                Section("Equipment") {
                    if let equipment = client.equipment, !equipment.isEmpty {
                        ForEach(Array(equipment.enumerated()), id: \.offset) { _, item in
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(item.brand ?? "Unknown Brand") \(item.model ?? "")")
                                    .font(.headline)
                                    .foregroundStyle(.white)

                                Text("Serial: \(item.serialNumber ?? "—")")
                                    .font(.footnote)
                                    .foregroundStyle(.white.opacity(0.68))

                                if let comment = item.comment, !comment.isEmpty {
                                    Text(comment)
                                        .font(.footnote)
                                        .foregroundStyle(.white.opacity(0.85))
                                }

                                if let dateAdded = item.dateAdded, !dateAdded.isEmpty {
                                    Text("Added: \(dateAdded)")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.60))
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    } else {
                        Text("No equipment on file")
                            .foregroundStyle(.white.opacity(0.68))
                    }
                }
                .listRowBackground(Color.white.opacity(0.08))
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(client.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func phoneURL(_ value: String) -> URL? {
        let phone = value.filter(\.isNumber)
        return URL(string: "tel://\(phone)")
    }

    private func mapURL(_ address: String) -> URL? {
        let encoded = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "http://maps.apple.com/?q=\(encoded)")
    }
}

#Preview {
    ClientsView()
        .environmentObject(AppSettings())
        .environmentObject(AppViewModel.preview)
}

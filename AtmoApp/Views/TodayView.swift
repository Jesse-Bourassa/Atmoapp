import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var viewModel: AppViewModel
    @EnvironmentObject private var session: SessionManager

    
    
    private var todaySchedules: [ScheduleItem] {
        let today = todayString()
        return viewModel.schedules
            .filter { $0.date == today }
            .sorted { $0.time < $1.time }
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
                            Text(settings.language == .english ? "Loading today’s jobs..." : "Chargement des travaux d’aujourd’hui...")
                                .foregroundStyle(.secondary)
                        }
                    } else if let error = viewModel.errorMessage {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.orange)

                            Text(error)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.red)

                            if let token = session.token {
                                Button(settings.language == .english ? "Try Again" : "Réessayer") {
                                    Task { await viewModel.refresh(token: token) }
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        .padding()
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 20) {
                                Color.clear
                                    .frame(height: 4)
                                TodayHeroSection(
                                    greeting: greetingText,
                                    dateText: formattedToday,
                                    jobCount: todaySchedules.count,
                                    nextJob: todaySchedules.first,
                                    language: settings.language
                                )

                                TodayStatsSection(
                                    todayCount: todaySchedules.count,
                                    totalCustomers: viewModel.customers.count,
                                    totalSchedules: viewModel.schedules.count
                                )

                                HStack {
                                    Text(settings.language == .english ? "Today’s Jobs" : "Travaux d’aujourd’hui")
                                        .font(.title2.bold())
                                        .foregroundStyle(.white)

                                    Spacer()

                                    if !todaySchedules.isEmpty {
                                        Text("\(todaySchedules.count)")
                                            .font(.footnote.weight(.semibold))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(Color.white.opacity(0.10))
                                            .clipShape(Capsule())
                                    }
                                }
                                .padding(.horizontal)

                                if todaySchedules.isEmpty {
                                    ContentUnavailableView(
                                        settings.language == .english ? "No jobs today" : "Aucun travail aujourd’hui",
                                        systemImage: "calendar.badge.exclamationmark",
                                        description: Text(settings.language == .english ? "You’re all clear for today." : "Vous êtes libre pour aujourd’hui.")
                                    )
                                    .foregroundStyle(.white, .secondary)
                                    .padding(.top, 24)
                                } else {
                                    LazyVStack(spacing: 14) {
                                        ForEach(todaySchedules) { item in
                                            TodayScheduleCard(item: item)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.top, 6)
                            .padding(.bottom, 24)
                        }
                        .refreshable {
                            if let token = session.token {
                                await viewModel.refresh(token: token)
                            }
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Text(settings.language == .english ? "Today" : "Aujourd’hui")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func todayString() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_CA_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private var formattedToday: String {
        let formatter = DateFormatter()
        formatter.locale = settings.language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateStyle = .full
        return formatter.string(from: Date())
    }

    private var formattedTodayShort: String {
        let formatter = DateFormatter()
        formatter.locale = settings.language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.setLocalizedDateFormatFromTemplate(settings.language == .english ? "EEE MMM d" : "EEE d MMM")
        return formatter.string(from: Date())
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())

        if settings.language == .french {
            switch hour {
            case 5..<12: return "Bonjour"
            case 12..<17: return "Bon après-midi"
            default: return "Bonsoir"
            }
        } else {
            switch hour {
            case 5..<12: return "Good morning"
            case 12..<17: return "Good afternoon"
            default: return "Good evening"
            }
        }
    }
}

private struct TodayStatsSection: View {
    @EnvironmentObject private var settings: AppSettings
    let todayCount: Int
    let totalCustomers: Int
    let totalSchedules: Int

    var body: some View {
        HStack(spacing: 12) {
            StatCard(title: titleForToday, value: "\(todayCount)", systemImage: "sun.max.fill")
            StatCard(title: "Clients", value: "\(totalCustomers)", systemImage: "person.3.fill")
            StatCard(title: titleForJobs, value: "\(totalSchedules)", systemImage: "wrench.and.screwdriver.fill")
        }
        .padding(.horizontal)
        .padding(.top, 2)
    }

    private var titleForToday: String {
        settings.language == .english ? "Today" : "Aujourd’hui"
    }

    private var titleForJobs: String {
        settings.language == .english ? "Jobs" : "Travaux"
    }
}

private struct TodayHeroSection: View {
    let greeting: String
    let dateText: String
    let jobCount: Int
    let nextJob: ScheduleItem?
    let language: Language

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(greeting)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)

            Text(dateText)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))

            Divider()
                .overlay(Color.white.opacity(0.10))

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(language == .english ? "Today’s workload" : "Charge du jour")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.72))

                    Text(workloadText)
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                }

                Spacer(minLength: 12)

                VStack(alignment: .trailing, spacing: 6) {
                    Text(language == .english ? "Next up" : "Prochain")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.72))

                    Text(localizedNextJobTime)
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                }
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

    private var localizedNextJobTime: String {
        guard let time = nextJob?.time else { return "—" }

        let formatter = DateFormatter()
        formatter.locale = language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateFormat = "HH:mm"

        guard let date = formatter.date(from: time) else { return time }

        if language == .french {
            formatter.dateFormat = "HH:mm"
        } else {
            formatter.dateFormat = "h:mm a"
        }

        return formatter.string(from: date)
    }

    private var workloadText: String {
        if language == .french {
            if jobCount == 0 {
                return "Aucun travail prévu"
            } else if jobCount == 1 {
                return "1 travail planifié"
            } else {
                return "\(jobCount) travaux planifiés"
            }
        } else {
            if jobCount == 0 {
                return "No jobs planned"
            } else if jobCount == 1 {
                return "1 job scheduled"
            } else {
                return "\(jobCount) jobs scheduled"
            }
        }
    }
}
private struct StatCard: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.white)

            Text(value)
                .font(.title.bold())
                .foregroundStyle(.white)

            Text(title)
                .font(.footnote.weight(.medium))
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

private struct TodayScheduleCard: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var viewModel: AppViewModel
    let item: ScheduleItem

    private var fallbackCustomer: Customer? {
        guard let userId = item.userId else { return nil }
        return viewModel.customers.first(where: { $0.id == userId })
    }

    private var displayName: String {
        item.name ?? fallbackCustomer?.name ?? (settings.language == .english ? "Unknown client" : "Client inconnu")
    }

    private var displayAddress: String {
        item.address ?? fallbackCustomer?.address ?? (settings.language == .english ? "No address" : "Aucune adresse")
    }

    private var displayPhone: String {
        item.phone ?? fallbackCustomer?.mainPhone ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(localizedTime)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)

                    Text(durationText)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                }

                Spacer()

                Text(jobTypeText)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(jobTypeColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(jobTypeColor.opacity(0.16))
                    .clipShape(Capsule())
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(displayName)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)

                Label(displayAddress, systemImage: "mappin.and.ellipse")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.68))
                    .labelStyle(.titleAndIcon)

                if !displayPhone.isEmpty {
                    Label(displayPhone, systemImage: "phone")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.68))
                        .labelStyle(.titleAndIcon)
                }
            }

            Divider()
                .overlay(Color.white.opacity(0.08))

            HStack(spacing: 10) {
                if let callURL = phoneURL(from: displayPhone) {
                    Link(destination: callURL) {
                        Label(settings.language == .english ? "Call" : "Appeler", systemImage: "phone.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                }

                if let mapURL = mapURL(for: displayAddress) {
                    Link(destination: mapURL) {
                        Label(settings.language == .english ? "Route" : "Itinéraire", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)
                    .tint(.white)
                }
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

    private var localizedTime: String {
        let formatter = DateFormatter()
        formatter.locale = settings.language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateFormat = "HH:mm"

        guard let date = formatter.date(from: item.time) else { return item.time }

        if settings.language == .french {
            formatter.dateFormat = "HH:mm"
        } else {
            formatter.dateFormat = "h:mm a"
        }

        return formatter.string(from: date)
    }

    private var durationText: String {
        if settings.language == .french {
            if item.duration == 1 {
                return "Durée estimée : 1 heure"
            } else {
                return "Durée estimée : \(item.duration) heures"
            }
        } else {
            if item.duration == 1 {
                return "Estimated duration: 1 hour"
            } else {
                return "Estimated duration: \(item.duration) hours"
            }
        }
    }

    private var jobTypeText: String {
        switch item.type.lowercased() {
        case "repair":
            return settings.language == .english ? "Repair" : "Réparation"
        case "installation":
            return settings.language == .english ? "Installation" : "Installation"
        case "maintenance":
            return settings.language == .english ? "Maintenance" : "Entretien"
        default:
            return item.type.capitalized
        }
    }

    private var jobTypeColor: Color {
        switch item.type.lowercased() {
        case "repair":
            return .orange
        case "installation":
            return .blue
        case "maintenance":
            return .green
        default:
            return .white
        }
    }

    private func phoneURL(from value: String) -> URL? {
        let phone = value.filter(\.isNumber)
        guard !phone.isEmpty else { return nil }
        return URL(string: "tel://\(phone)")
    }

    private func mapURL(for address: String) -> URL? {
        guard !address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let encoded = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "http://maps.apple.com/?q=\(encoded)")
    }
}


//
//  CalendarView.swift
//  AtmoApp
//
//  Created by Jesse Bourassa on 2026-03-11.
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var currentMonthStart = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: Date())) ?? Date()
    @State private var selectedDate = Date()

    private var calendar: Calendar { Calendar.current }

    private var groupedSchedules: [Date: [ScheduleItem]] {
        Dictionary(grouping: viewModel.schedules) { item in
            startOfDay(for: item.date)
        }
    }

    private var selectedDaySchedules: [ScheduleItem] {
        groupedSchedules[calendar.startOfDay(for: selectedDate)] ?? []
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
                            Text(settings.language == .english ? "Loading calendar..." : "Chargement du calendrier...")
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

                                CalendarHeroSection(
                                    title: settings.language == .english ? "Calendar" : "Calendrier",
                                    subtitle: settings.language == .english
                                        ? "View upcoming jobs, browse each day, and plan the month ahead."
                                        : "Consultez les travaux à venir, parcourez chaque journée et planifiez le mois à l’avance.",
                                    monthText: localizedMonthYear,
                                    selectedDateText: localizedSelectedDate,
                                    selectedCount: selectedDaySchedules.count,
                                    language: settings.language
                                )

                                CalendarMonthHeader(
                                    currentMonthStart: $currentMonthStart,
                                    language: settings.language
                                )

                                CalendarMonthGrid(
                                    currentMonthStart: currentMonthStart,
                                    groupedSchedules: groupedSchedules,
                                    selectedDate: $selectedDate,
                                    language: settings.language
                                )

                                CalendarDayScheduleList(
                                    date: selectedDate,
                                    schedules: selectedDaySchedules,
                                    language: settings.language
                                )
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
                        Text(settings.language == .english ? "Calendar" : "Calendrier")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)

                        Text(localizedMonthToolbar)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.65))
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func startOfDay(for dateString: String) -> Date {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_CA_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let parsedDate = formatter.date(from: dateString) ?? Date()
        return calendar.startOfDay(for: parsedDate)
    }

    private var localizedMonthToolbar: String {
        let formatter = DateFormatter()
        formatter.locale = settings.language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: currentMonthStart)
    }

    private var localizedMonthYear: String {
        let formatter = DateFormatter()
        formatter.locale = settings.language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: currentMonthStart)
    }

    private var localizedSelectedDate: String {
        let formatter = DateFormatter()
        formatter.locale = settings.language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateStyle = .full
        return formatter.string(from: selectedDate)
    }
}

private struct CalendarHeroSection: View {
    let title: String
    let subtitle: String
    let monthText: String
    let selectedDateText: String
    let selectedCount: Int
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
                CalendarMiniStatCard(
                    value: monthText,
                    title: language == .english ? "Month" : "Mois",
                    systemImage: "calendar"
                )

                CalendarMiniStatCard(
                    value: "\(selectedCount)",
                    title: language == .english ? "Selected day" : "Jour choisi",
                    systemImage: "calendar.badge.clock"
                )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(language == .english ? "Selected date" : "Date sélectionnée")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.72))

                Text(selectedDateText)
                    .font(.headline)
                    .foregroundStyle(.white)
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

private struct CalendarMiniStatCard: View {
    let value: String
    let title: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(.white)

            Text(value)
                .font(.headline.bold())
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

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

private struct CalendarMonthHeader: View {
    @Binding var currentMonthStart: Date
    let language: Language

    private var title: String {
        let formatter = DateFormatter()
        formatter.locale = language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: currentMonthStart)
    }

    var body: some View {
        HStack {
            Button {
                currentMonthStart = Calendar.current.date(byAdding: .month, value: -1, to: currentMonthStart) ?? currentMonthStart
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }

            Spacer()

            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)

            Spacer()

            Button {
                currentMonthStart = Calendar.current.date(byAdding: .month, value: 1, to: currentMonthStart) ?? currentMonthStart
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }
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

private struct CalendarMonthGrid: View {
    let currentMonthStart: Date
    let groupedSchedules: [Date: [ScheduleItem]]
    @Binding var selectedDate: Date
    let language: Language

    private var calendar: Calendar { Calendar.current }

    private var daysInMonth: Range<Int> {
        calendar.range(of: .day, in: .month, for: currentMonthStart) ?? 1..<2
    }

    private var firstWeekday: Int {
        calendar.component(.weekday, from: currentMonthStart)
    }

    private var leadingBlankDays: Int {
        (firstWeekday + 5) % 7
    }

    private var days: [Date?] {
        let blanks = Array(repeating: Date?.none, count: leadingBlankDays)
        let realDays = daysInMonth.compactMap { day in
            calendar.date(bySetting: .day, value: day, of: currentMonthStart)
        }
        return blanks + realDays
    }

    private var localizedWeekdays: [String] {
        language == .english
            ? ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
            : ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"]
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                ForEach(localizedWeekdays, id: \.self) { weekday in
                    Text(weekday)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.72))
                        .frame(maxWidth: .infinity)
                }
            }

            ForEach(0..<(Int(ceil(Double(days.count) / 7.0))), id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(0..<7, id: \.self) { column in
                        let index = row * 7 + column
                        if index < days.count, let date = days[index] {
                            CalendarDayCell(
                                date: date,
                                scheduleCount: groupedSchedules[calendar.startOfDay(for: date)]?.count ?? 0,
                                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                isToday: calendar.isDateInToday(date)
                            ) {
                                selectedDate = date
                            }
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.clear)
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .padding(.horizontal)
    }
}

private struct CalendarDayCell: View {
    let date: Date
    let scheduleCount: Int
    let isSelected: Bool
    let isToday: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                Text(dayNumber)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(textColor)

                if scheduleCount > 0 {
                    Text("\(scheduleCount)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(isSelected ? .white : .blue)
                } else if isToday {
                    Circle()
                        .fill(isSelected ? Color.white : Color.blue)
                        .frame(width: 8, height: 8)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 8, height: 8)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(6)
            .background(backgroundView)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
    }

    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private var textColor: Color {
        if isSelected { return .white }
        if isToday { return .blue }
        return .white
    }

    @ViewBuilder
    private var backgroundView: some View {
        if isSelected {
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.95),
                    Color.blue.opacity(0.70)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else if isToday {
            Color.blue.opacity(0.14)
        } else {
            Color.white.opacity(0.04)
        }
    }
}

private struct CalendarDayScheduleList: View {
    let date: Date
    let schedules: [ScheduleItem]
    let language: Language

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(language == .english ? "Jobs for the day" : "Travaux de la journée")
                        .font(.title3.bold())
                        .foregroundStyle(.white)

                    Text(dateTitle)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.68))
                }

                Spacer()

                Text("\(schedules.count)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.10))
                    .clipShape(Capsule())
            }

            if schedules.isEmpty {
                Text(language == .english ? "No jobs" : "Aucun travail")
                    .foregroundStyle(.white.opacity(0.68))
            } else {
                ForEach(sortedSchedules) { item in
                    CalendarScheduleCard(item: item, language: language)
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
        .padding(.horizontal)
    }

    private var sortedSchedules: [ScheduleItem] {
        schedules.sorted { $0.time < $1.time }
    }

    private var dateTitle: String {
        let formatter = DateFormatter()
        formatter.locale = language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateStyle = .full
        return formatter.string(from: date)
    }
}

private struct CalendarScheduleCard: View {
    let item: ScheduleItem
    let language: Language

    private var displayName: String {
        item.name ?? (language == .english ? "Unknown client" : "Client inconnu")
    }

    private var displayAddress: String {
        item.address ?? (language == .english ? "No address" : "Aucune adresse")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(localizedTime)
                    .font(.headline)
                    .foregroundStyle(.white)

                Spacer()

                Text(jobTypeText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(jobTypeColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(jobTypeColor.opacity(0.16))
                    .clipShape(Capsule())
            }

            Text(displayName)
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)

            Text(displayAddress)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.68))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.06))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var localizedTime: String {
        let formatter = DateFormatter()
        formatter.locale = language == .english ? Locale(identifier: "en_CA") : Locale(identifier: "fr_CA")
        formatter.dateFormat = "HH:mm"

        guard let date = formatter.date(from: item.time) else { return item.time }

        if language == .french {
            formatter.dateFormat = "HH:mm"
        } else {
            formatter.dateFormat = "h:mm a"
        }

        return formatter.string(from: date)
    }

    private var jobTypeText: String {
        switch item.type.lowercased() {
        case "repair":
            return language == .english ? "Repair" : "Réparation"
        case "installation":
            return language == .english ? "Installation" : "Installation"
        case "maintenance":
            return language == .english ? "Maintenance" : "Entretien"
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
}

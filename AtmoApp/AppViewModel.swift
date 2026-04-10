//
//  AppViewModel.swift
//  AtmoApp
//
//  Created by Jesse Bourassa on 2026-03-11.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class AppViewModel: ObservableObject {
    @Published var customers: [Customer] = []
    @Published var schedules: [ScheduleItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadData(token: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let fetchedSchedules = try await APIService.shared.fetchSchedules()
            self.schedules = fetchedSchedules
            print("✅ schedules loaded:", fetchedSchedules.count)
        } catch {
            print("❌ schedules failed:", error.localizedDescription)
            errorMessage = "Schedules: \(error.localizedDescription)"
            isLoading = false
            return
        }

        do {
            let fetchedCustomers = try await APIService.shared.fetchCustomers(token: token)
            self.customers = fetchedCustomers
            print("✅ customers loaded:", fetchedCustomers.count)
        } catch {
            print("❌ customers failed:", error.localizedDescription)
            errorMessage = "Customers: \(error.localizedDescription)"
            isLoading = false
            return
        }

        isLoading = false
    }
}
extension AppViewModel {
    static var preview: AppViewModel {
        let vm = AppViewModel()
        vm.isLoading = false
        vm.errorMessage = nil

        let today = Self.todayStringForPreview()

        vm.customers = [
            Customer(
                id: "cust1",
                name: "John Smith",
                email: "john@example.com",
                mainPhone: "5145551234",
                telephone: "5145551234",
                address: "123 Main St, Montreal, QC",
                role: "customer",
                equipment: [
                    EquipmentItem(
                        brand: "Lennox",
                        model: "XC25",
                        serialNumber: "SN123456",
                        comment: "Annual maintenance due",
                        dateAdded: today
                    )
                ]
            ),
            Customer(
                id: "cust2",
                name: "Sarah Johnson",
                email: "sarah@example.com",
                mainPhone: "4385556789",
                telephone: "4385556789",
                address: "456 Maple Ave, Brossard, QC",
                role: "customer",
                equipment: [
                    EquipmentItem(
                        brand: "Daikin",
                        model: "DX20VC",
                        serialNumber: "SN789012",
                        comment: "Installed last year",
                        dateAdded: today
                    )
                ]
            )
        ]

        vm.schedules = [
            ScheduleItem(
                id: "sch1",
                name: "John Smith",
                phone: "5145551234",
                email: "john@example.com",
                address: "123 Main St, Montreal, QC",
                notes: "Annual maintenance due",
                type: "repair",
                equipmentType: "Central Air Conditioner",
                date: today,
                time: "09:00",
                duration: 3,
                status: "new"
            ),
            ScheduleItem(
                id: "sch2",
                name: "Sarah Johnson",
                phone: "4385556789",
                email: "sarah@example.com",
                address: "456 Maple Ave, Brossard, QC",
                notes: "Installed last year",
                type: "installation",
                equipmentType: "Heat Pump",
                date: today,
                time: "13:30",
                duration: 8,
                status: "confirmed"
            )
        ]

        return vm
    }

    static var loadingPreview: AppViewModel {
        let vm = AppViewModel()
        vm.isLoading = true
        return vm
    }

    static var errorPreview: AppViewModel {
        let vm = AppViewModel()
        vm.errorMessage = "Failed to load schedule."
        return vm
    }

    private static func todayStringForPreview() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}
extension AppViewModel {
    func refresh(token: String) async {
        await loadData(token: token)
    }

    var todaySchedulesSorted: [ScheduleItem] {
        let today = Self.todayStringForPreview()
        return schedules
            .filter { $0.date == today }
            .sorted { $0.time < $1.time }
    }

    var totalCustomers: Int { customers.count }
    var totalSchedules: Int { schedules.count }
    var todayJobCount: Int { todaySchedulesSorted.count }
}

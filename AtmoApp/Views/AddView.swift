//
//  AddView.swift
//  AtmoApp
//
//  Created by Jesse Bourassa on 2026-03-11.
//

import SwiftUI

struct AddView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Button { } label: {
                    Label("Add Client", systemImage: "person.badge.plus")
                        .font(.title2)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)

                Button { } label: {
                    Label("Add Appointment", systemImage: "calendar.badge.plus")
                        .font(.title2)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.bordered)

                Spacer()
            }
            .padding()
            .navigationTitle(settings.language == .english ? "Add" : "Ajouter")
        }
    }
}
#Preview {
    AddView()
        .environmentObject(AppSettings())
}

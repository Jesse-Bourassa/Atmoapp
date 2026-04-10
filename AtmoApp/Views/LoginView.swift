//
//  LoginView.swift
//  AtmoApp
//
//  Created by Jesse Bourassa on 2026-03-11.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var session: SessionManager
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var error: String?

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

                VStack(spacing: 24) {
                    Spacer(minLength: 40)

                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.16))
                                .frame(width: 88, height: 88)

                            Image(systemName: "snowflake.circle.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(.white, .blue)
                        }

                        VStack(spacing: 6) {
                            Text("Atmosf’air")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(.white)

                            Text(settings.language == .english
                                 ? "Sign in to manage jobs, clients, and your daily schedule."
                                 : "Connectez-vous pour gérer les travaux, les clients et votre horaire.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.72))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 20)
                        }
                    }

                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(settings.language == .english ? "Email" : "Courriel")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.8))

                            TextField(settings.language == .english ? "you@example.com" : "vous@exemple.com", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                                .background(Color.white.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .foregroundStyle(.white)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text(settings.language == .english ? "Password" : "Mot de passe")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.8))

                            SecureField(settings.language == .english ? "Enter your password" : "Entrez votre mot de passe", text: $password)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                                .background(Color.white.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .foregroundStyle(.white)
                        }

                        if let error {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.orange)

                                Text(error)
                                    .font(.footnote)
                                    .foregroundStyle(.white.opacity(0.9))
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.red.opacity(0.25), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        Button {
                            Task { await signIn() }
                        } label: {
                            HStack {
                                Spacer()

                                if isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text(settings.language == .english ? "Sign In" : "Connexion")
                                        .font(.headline.weight(.semibold))
                                        .foregroundStyle(.white)
                                }

                                Spacer()
                            }
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color.blue.opacity(0.95),
                                        Color.blue.opacity(0.72)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .disabled(isLoading || email.isEmpty || password.isEmpty)
                        .opacity(isLoading || email.isEmpty || password.isEmpty ? 0.6 : 1)
                    }
                    .padding(22)
                    .background(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.white.opacity(0.06), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    @MainActor
    private func signIn() async {
        error = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.login(email: email, password: password)
            session.token = response.token
        } catch {
            self.error = error.localizedDescription
        }
    }
}

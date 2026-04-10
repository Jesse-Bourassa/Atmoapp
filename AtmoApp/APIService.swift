//
//  APIService.swift
//  AtmoApp
//
//  Created by Jesse Bourassa on 2026-03-11.
//

import Foundation

final class APIService {
    static let shared = APIService()
    private init() {}

    private let baseURL = "https://api.atmosfair.ca"

    func login(email: String, password: String) async throws -> LoginResponse {
        guard let url = URL(string: "\(baseURL)/api/auth/login") else {
            throw APIServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(LoginRequest(email: email, password: password))

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIServiceError.invalidResponse
        }

        guard 200...299 ~= httpResponse.statusCode else {
            let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data)
            throw APIServiceError.serverMessage(apiError?.message ?? "Login failed.")
        }

        do {
            return try JSONDecoder().decode(LoginResponse.self, from: data)
        } catch {
            throw APIServiceError.decodingFailed
        }
    }

    func fetchCustomers(token: String) async throws -> [Customer] {
        guard let url = URL(string: "\(baseURL)/api/users/customers") else {
            throw APIServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIServiceError.invalidResponse
        }

        print("CUSTOMERS URL:", url.absoluteString)
        print("CUSTOMERS STATUS:", httpResponse.statusCode)
        print("CUSTOMERS BODY:", String(data: data, encoding: .utf8) ?? "nil")

        guard 200...299 ~= httpResponse.statusCode else {
            let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data)
            throw APIServiceError.serverMessage(apiError?.message ?? "Failed to fetch customers.")
        }

        do {
            return try JSONDecoder().decode([Customer].self, from: data)
        } catch {
            print("CUSTOMERS DECODE ERROR:", error)
            throw APIServiceError.decodingFailed
        }
    }

    func fetchSchedules() async throws -> [ScheduleItem] {
        guard let url = URL(string: "\(baseURL)/api/schedule") else {
            throw APIServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIServiceError.invalidResponse
        }

        print("SCHEDULES URL:", url.absoluteString)
        print("SCHEDULES STATUS:", httpResponse.statusCode)
        print("SCHEDULES BODY:", String(data: data, encoding: .utf8) ?? "nil")

        guard 200...299 ~= httpResponse.statusCode else {
            let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data)
            throw APIServiceError.serverMessage(apiError?.message ?? "Failed to fetch schedules.")
        }

        do {
            return try JSONDecoder().decode([ScheduleItem].self, from: data)
        } catch {
            print("SCHEDULES DECODE ERROR:", error)
            throw APIServiceError.decodingFailed
        }
    }
}

//
//  Models.swift
//  AtmoApp
//
//  Created by Jesse Bourassa on 2026-03-11.
//

import Foundation

enum APIServiceError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverMessage(String)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .invalidResponse:
            return "Invalid server response."
        case .serverMessage(let message):
            return message
        case .decodingFailed:
            return "Failed to decode server response."
        }
    }
}

struct APIErrorResponse: Codable {
    let message: String
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct LoginResponse: Codable {
    let message: String
    let token: String
    let user: LoggedInUser
}

struct LoggedInUser: Codable, Hashable {
    let id: String
    let name: String
    let email: String
    let mainPhone: String
    let telephone: String
    let address: String
    let role: String
}

struct Customer: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var email: String
    var mainPhone: String
    var telephone: String
    var address: String
    var role: String
    var equipment: [EquipmentItem]?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, email, mainPhone, telephone, address, role, equipment
    }
}

struct EquipmentItem: Codable, Hashable {
    var brand: String?
    var model: String?
    var serialNumber: String?
    var comment: String?
    var dateAdded: String?
}

struct ScheduleItem: Codable, Identifiable, Hashable {
    var id: String
    var userId: String?
    var name: String?
    var phone: String?
    var email: String?
    var address: String?
    var notes: String?
    var type: String
    var equipmentType: String?
    var date: String
    var time: String
    var duration: Int
    var status: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId
        case name
        case phone
        case email
        case address
        case notes
        case type
        case equipmentType
        case date
        case time
        case duration
        case status
    }
}

enum Language: String {
    case english, french
}

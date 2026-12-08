//
//  ResponsesResponse.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 26/11/26.
//

import Foundation

struct ResponsesAPIResult: Decodable {
    let output: [ResponseOutput]
}

struct ResponseOutput: Decodable {
    let content: [ResponseContent]?
}

struct ResponseContent: Decodable {
    let type: String
    let text: String?
}

struct BrainDumpResponseWrapper: Decodable {
    let items: [BrainDumpItem]
}

struct BrainDumpItem: Codable, Identifiable, Sendable, Equatable {
    let id = UUID()
       let type: ItemCategory
       let title: String
       let notes: String?
       let date: String?
       let time: String?
       let priority: ItemPriority
       
       enum CodingKeys: String, CodingKey {
           case type, title, notes, date, time, priority
       }
    func toDTO() -> OrganizerItems {
        OrganizerItems(type: self.type, title: title, notes: notes, date: date, time: time, priority: priority)
    }
}

enum ItemCategory: String, Codable, Sendable {
    case task, reminder, event, shopping, idea, note
    case followUp = "follow_up"
}

enum ItemPriority: String, Codable, Sendable {
    case low, medium, high
}

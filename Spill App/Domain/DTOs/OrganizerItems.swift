//
//  OrganizerItems.swift
//  SpillApp
//
//  Created by Ashutosh Bhatt on 07/12/26.
//
import Foundation

struct OrganizerItems: Identifiable, Sendable, Equatable {
    let id = UUID()
    let type: Category
    let title: String
    let notes: String?
    let date: String?
    let time: String?
    let priority: Priority
    
    init(type: ItemCategory, title: String, notes: String?, date: String?, time: String?, priority: ItemPriority) {
        self.type = Category(rawValue: type.rawValue) ?? .task
        self.title = title
        self.notes = notes
        self.date = date
        self.time = time
        self.priority = Priority(rawValue: priority.rawValue) ?? .medium
    }
}

enum Category: String, Sendable {
    case task, reminder, event, shopping, idea, note, followUp
}

enum Priority: String, Sendable {
    case low, medium, high
}

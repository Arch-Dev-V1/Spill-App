//
//  BrainDumpServiceRepository.swift
//  SpillApp
//
//  Created by Ashutosh Bhatt on 07/12/26.
//

import Foundation
enum BrainDumpAIError: Error, Equatable {
    case invalidResponse
    case error(message: String)
    case emptyOutput
}

protocol BrainDumpServiceRepository: Sendable {
    func organize(from text: String) async throws -> [OrganizerItems]
}

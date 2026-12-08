//
//  TextOrganizingService.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 20/11/26.
//

protocol BrainDumpOrganizingService: Sendable {
    func organize(text: String) async throws -> [BrainDumpItem]
}

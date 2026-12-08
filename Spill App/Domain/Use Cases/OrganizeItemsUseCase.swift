//
//  OrganizeItemsUseCase.swift
//  SpillApp
//
//  Created by Ashutosh Bhatt on 07/12/26.
//

protocol OrganizeItemsUseCase {
    func execute(from text: String) async throws -> [OrganizerItems]
}

struct OpenAIOrganizeItemsUseCase: OrganizeItemsUseCase {
    private let repository: BrainDumpServiceRepository
    init(repository: BrainDumpServiceRepository) {
        self.repository = repository
    }
    
    func execute(from text: String) async throws -> [OrganizerItems] {
        return try await repository.organize(from: text)
    }    
}

//
//  OpenAIAudioTranscriptionUseCaseTests.swift
//  SpillApp
//
//  Created by Ashutosh Bhatt on 09/12/26.
//
import Foundation
import Testing
@testable import SpillApp

struct OpenAIOrganizeItemsUseCaseTests {
    @Test func executeReturnsItemsFromRepository() async throws {
        let expectedItems: [OrganizerItems] = []
        let repository = await MockBrainDumpRepository(result: .success(expectedItems))
        let sut = await OpenAIOrganizeItemsUseCase(repository: repository)
        
        let transcript = "Buy milk and call Rahul."
        let result = try await sut.execute(from: transcript)
        
        #expect(result == expectedItems)
    }
}

final class MockBrainDumpRepository: BrainDumpServiceRepository {
    private let result: Result<[OrganizerItems], TestError>
    private(set) var receivedText: String?
    
   fileprivate init(result: Result<[OrganizerItems], TestError>) {
        self.result = result
    }
    func organize(from text: String) async throws -> [SpillApp.OrganizerItems] {
        receivedText = text
        return try result.get()
    }
    
    
}
// MARK: - Test Error

private enum TestError: Error, Equatable {
    case repositoryFailure
}

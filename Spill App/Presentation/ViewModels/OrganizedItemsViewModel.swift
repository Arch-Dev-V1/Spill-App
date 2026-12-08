//
//  OrganizedItemsViewModel.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 21/11/26.
//

import Observation
import Foundation
import SwiftUI

@Observable
class OrganizedItemsViewModel {
    private let organizeItemsUseCase: OrganizeItemsUseCase
    var items = [OrganizerItems]()
    var errorMessage = ""
    
    init(organizeItemsUseCase: OrganizeItemsUseCase) {
        self.organizeItemsUseCase = organizeItemsUseCase
    }

    func organizeItems(using transcript: String) async {
        do {
            items = try await organizeItemsUseCase.execute(from: transcript)
            
        } catch let error as BrainDumpAIError {
            switch error {
                
            case .invalidResponse:
                errorMessage = "Response is not valid"
            case .error(message: let message):
                errorMessage = message
            case .emptyOutput:
                errorMessage = "Unable to get response please try later"
            }
        } catch {
            errorMessage = "Unknown error"
        }
    }
}

//
//  OrganizedItemsView.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 21/11/26.
//

import SwiftUI

struct OrganizedItemsView: View {
    @State var viewModel: OrganizedItemsViewModel
    
    let transcript: String
    var body: some View {
      Text("THis is test item")
            .accessibilityIdentifier("test-item")
    }
}

#Preview {
    OrganizedItemsView(viewModel: OrganizedItemsViewModel(organizeItemsUseCase: OpenAIOrganizeItemsUseCase(repository: OpenAIBrainDumpService(apiClient: HttpClient()))), transcript: "")
}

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
        List(viewModel.items) { item in
            BrainDumpItemCard(item: item)
        }
        .task {
            await viewModel.organizeItems(using: transcript)
        }
    }
}

struct BrainDumpItemCard: View {
    let item: OrganizerItems
    
    var body: some View {
        // Top row: category and priority
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                categoryLabel
                Spacer()
                priorityLabel
            }
            // Title
            Text(item.title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary)
            // Notes
            if let notes = item.notes, !notes.isEmpty {
                Text(notes)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Date and time
            if item.date != nil || item.time != nil {
                HStack(spacing: 8) {
                    
                    Image(systemName: "calendar")
                        .foregroundStyle(.secondary)
                    
                    if let date = item.date {
                        Text(date)
                    }
                    
                    if let time = item.time {
                        Text(time)
                    }
                }
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    private var categoryLabel: some View {
        HStack(spacing: 6) {
            Image(systemName: categoryIcon)
            Text(categoryName)
        }
        .foregroundStyle(categoryColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(categoryColor.opacity(0.12))
        .clipShape(Capsule())
    }
    private var priorityLabel: some View {
        Text(item.priority.rawValue.uppercased())
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(priorityColor)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(priorityColor.opacity(0.12))
            .clipShape(Capsule())
    }
    private var categoryName: String {
        switch item.type {
        case .task: return "TASK"
        case .reminder: return "REMINDER"
        case .event: return "EVENT"
        case .shopping: return "SHOPPING"
        case .idea: return "IDEA"
        case .note: return "NOTE"
        case .followUp: return "FOLLOW UP"
        }
    }
    private var categoryIcon: String {
        switch item.type {
        case .task: return "checkmark.circle"
        case .reminder: return "bell"
        case .event: return "calendar"
        case .shopping: return "cart"
        case .idea: return "lightbulb"
        case .note: return "note.text"
        case .followUp: return "person.crop.circle.badge.clock"
        }
    }
    private var categoryColor: Color {
        switch item.type {
        case .task: return .blue
        case .reminder: return .orange
        case .event: return .purple
        case .shopping: return .green
        case .idea: return .yellow
        case .note: return .gray
        case .followUp: return .pink
        }
    }
    private var priorityColor: Color {
        switch item.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .gray
        }
    }
}

#Preview {
    OrganizedItemsView(viewModel: OrganizedItemsViewModel(organizeItemsUseCase: OpenAIOrganizeItemsUseCase(repository: OpenAIBrainDumpService(apiClient: HttpClient()))), transcript: "")
}

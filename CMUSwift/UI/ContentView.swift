//
//  ContentView.swift
//  CMUSwift
//
//  Created by Artem Lobachev on 03.10.2025.
//

import SwiftUI

struct ContentView: View {
    @State private var viewModel = MerchantsViewModel()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Loading & Error States
                if viewModel.isLoading {
                    ProgressView("Loading merchants...")
                        .padding()
                }
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 4)
                }
                
                // Sticky Header with Tag Filter
                TagFilterHeaderView(merchantsManager: viewModel.merchantsManager)
                
                // Merchants List
                MerchantsListView(merchantsManager: viewModel.merchantsManager)
            }
            .task {
                await viewModel.loadMerchantsIfNeeded()
            }
        }
    }
}

#Preview {
    ContentView()
}

// MARK: - Tag Filter Header View

struct TagFilterHeaderView: View {
    @ObservedObject var merchantsManager: MerchantsSwiftImpl
    @State private var isDropdownExpanded = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with dropdown button
            HStack {
                Text("Filter by tags")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isDropdownExpanded.toggle()
                    }
                }) {
                    HStack(spacing: 8) {
                        Text(selectedTagsText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        
                        Image(systemName: "chevron.down")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .rotationEffect(.degrees(isDropdownExpanded ? 180 : 0))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color(.tertiarySystemBackground))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(Color(.separator), lineWidth: 0.5)
                            )
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
            
            // Dropdown content
            if isDropdownExpanded {
                TagDropdownContent(merchantsManager: merchantsManager)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            
            // Clear all tags button (only show if tags are selected)
            if !merchantsManager.selectedTags.isEmpty {
                HStack {
                    Button("Clear All") {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            merchantsManager.clearSelectedTags()
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.red)
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                .background(Color(.systemBackground))
            }
        }
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)
        )
    }
    
    private var selectedTagsText: String {
        let selectedCount = merchantsManager.selectedTags.count
        if selectedCount == 0 {
            return "All tags"
        } else if selectedCount == 1 {
            return merchantsManager.selectedTags.first ?? "1 tag"
        } else {
            return "\(selectedCount) tags"
        }
    }
}


// MARK: - Merchants List View

struct MerchantsListView: View {
    @ObservedObject var merchantsManager: MerchantsSwiftImpl

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(merchantsManager.selectedMerchants, id: \.id) { merchant in
                    MerchantCardView(merchant: merchant)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}

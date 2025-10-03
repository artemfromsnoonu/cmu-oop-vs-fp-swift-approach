//
//  TagDropdownContent.swift
//  CMUSwift
//
//  Created by Artem Lobachev on 03.10.2025.
//

import SwiftUI

// MARK: - Tag Dropdown Content

struct TagDropdownContent: View {
    @ObservedObject var merchantsManager: MerchantsSwiftImpl
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.adaptive(minimum: 120), spacing: 8)
        ], alignment: .leading, spacing: 8) {
            ForEach(Array(merchantsManager.allTags).sorted(), id: \.self) { tag in
                TagFilterButton(
                    tag: tag,
                    isSelected: merchantsManager.selectedTags.contains(tag)
                ) {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        merchantsManager.toggleTag(tag: tag)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .background(Color(.systemBackground))
    }
}

// MARK: - Tag Filter Button

struct TagFilterButton: View {
    let tag: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(tag)
                .font(.subheadline)
                .fontWeight(isSelected ? .medium : .regular)
                .foregroundStyle(isSelected ? .white : .primary)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isSelected ? .blue : Color(.tertiarySystemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(
                                    isSelected ? .clear : Color(.separator),
                                    lineWidth: 0.5
                                )
                        )
                )
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isSelected)
    }
}

#Preview {
    // Mock data for preview
    let mockMerchants = [
        MerchantModel(
            id: 1,
            name: "Blue Bottle Coffee",
            logo: "https://picsum.photos/600/400?random=1",
            tags: ["Coffee", "Bakery", "Wi‑Fi", "Outdoor Seating"],
            rating: 4.5
        ),
        MerchantModel(
            id: 2,
            name: "The Artisan Deli & Market",
            logo: "https://picsum.photos/600/400?random=2",
            tags: ["Coffee", "Deli", "Organic", "Takeout", "Family Friendly"],
            rating: 4.2
        )
    ]
    
    let manager = MerchantsSwiftImpl(merchants: mockMerchants)
    
    return TagDropdownContent(merchantsManager: manager)
        .padding()
}

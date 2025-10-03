import SwiftUI
import Foundation

struct MerchantCardView: View {
    let merchant: MerchantModel

    var body: some View {
        VStack(spacing: 0) {
            // Image at the top
            AsyncImage(url: URL(string: merchant.logo)) { phase in
                switch phase {
                case .empty:
                    ZStack {
                        Rectangle()
                            .fill(LinearGradient(colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)], startPoint: .top, endPoint: .bottom))
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                    }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    ZStack {
                        Rectangle()
                            .fill(LinearGradient(colors: [Color.gray.opacity(0.2), Color.gray.opacity(0.1)], startPoint: .top, endPoint: .bottom))
                        Image(systemName: "photo.slash")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                    }
                @unknown default:
                    Color.secondary.opacity(0.2)
                }
            }
            .frame(height: 140)
            .frame(maxWidth: .infinity)
            .clipped()

            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text(merchant.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    StarRatingView(rating: merchant.rating)
                    Text(String(format: "%.1f", ratingClamped))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                TagListView(tags: merchant.tags)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color(.separator), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private var ratingClamped: Double {
        min(max(merchant.rating, 0), 5)
    }
}

private struct StarRatingView: View {
    let rating: Double // 0...5

    var body: some View {
        let clamped = min(max(rating, 0), 5)
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { index in
                let starValue = Double(index)
                if clamped >= starValue {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                } else if clamped >= starValue - 0.5 {
                    Image(systemName: "star.leadinghalf.filled")
                        .foregroundStyle(.yellow)
                } else {
                    Image(systemName: "star")
                        .foregroundStyle(.yellow)
                }
            }
        }
        .font(.subheadline)
    }
}

private struct TagListView: View {
    let tags: [String]

    var body: some View {
        if tags.isEmpty {
            EmptyView()
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color.secondary.opacity(0.15))
                        )
                }
            }
        }
    }
}

#Preview("Merchant Card") {
    ScrollView {
        VStack(spacing: 16) {
            MerchantCardView(
                merchant: MerchantModel(
                    id: 1,
                    name: "Blue Bottle Coffee Roasters",
                    logo: "https://picsum.photos/600/400",
                    tags: ["Coffee", "Bakery", "Wi‑Fi", "Outdoor Seating"],
                    rating: 4.3
                )
            )

            MerchantCardView(
                merchant: MerchantModel(
                    id: 2,
                    name: "The Artisan Deli & Market with a Quite Long Name to Truncate",
                    logo: "",
                    tags: ["Deli", "Organic", "Takeout", "Family Friendly", "Parking"],
                    rating: 3.7
                )
            )

            MerchantCardView(
                merchant: MerchantModel(
                    id: 3,
                    name: "Lots of Tags & One Very Long Tag",
                    logo: "https://picsum.photos/600/402",
                    tags: [
                        "Breakfast", "Lunch", "Dinner", "Brunch", "Vegan Options", "Vegetarian", "Gluten-Free", "Pet Friendly",
                        "Live Music", "Reservations", "Open Late", "Family Friendly", "Curbside Pickup", "Delivery",
                        "ExtremelyLongTagNameThatShouldTruncateAtOneLineWithoutWrappingOrBreakingTheLayout", "Outdoor Seating",
                        "Wheelchair Accessible", "Craft Beer", "Cocktails", "Happy Hour", "Kid's Menu", "Locally Sourced",
                        "Farm to Table", "Organic", "Parking", "Wi‑Fi"
                    ],
                    rating: 4.9
                )
            )
        }
        .padding()
    }
    .background(Color(.systemBackground))
}

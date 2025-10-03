import Foundation

public enum NetworkError: Error, LocalizedError {
    case invalidURL
    case transportError(Error)
    case requestFailed(Int)
    case decodingFailed(Error)
    case missingData

    public var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .transportError(let err): return "Transport error: \(err.localizedDescription)"
        case .requestFailed(let code): return "Request failed with status code: \(code)"
        case .decodingFailed(let err): return "Decoding failed: \(err.localizedDescription)"
        case .missingData: return "Missing data"
        }
    }
}

// MARK: - Response DTOs

private struct MerchantsResponseDTO: Decodable {
    let merchant_data: [MerchantDTO]?
}

private struct MerchantDTO: Decodable {
    let id: Int?
    let name: String?
    let english_name: String?
    let image_url: String?
    let rating: String?
    let tag: [String]?
}

// MARK: - Loader

public final class MerchantsNetworkLoader: MerchantsLoader {

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func loadMerchants() async throws -> [MerchantModel] {
        let urlString = "https://admin.snoonu.com/api/v5/merchants?category_id=62&has_drivethru=false&has_takeaway=false&include_sliders=true&is_favorite_merchant=false&is_free_delivery=false&is_subcategory=false&is_top_rated=false&page=1&price_range=0&slider_page_size=5&sort_by=recommended_desc"
        guard let url = URL(string: urlString) else { throw NetworkError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("en", forHTTPHeaderField: "language")
        request.setValue("25.316422", forHTTPHeaderField: "latitude")
        request.setValue("51.4401857", forHTTPHeaderField: "longitude")

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw NetworkError.missingData }
            guard (200..<300).contains(http.statusCode) else { throw NetworkError.requestFailed(http.statusCode) }

            let decoder = JSONDecoder()
            let root = try decoder.decode(MerchantsResponseDTO.self, from: data)
            let merchants = (root.merchant_data ?? []).compactMap { map($0) }
            return merchants
        } catch let decoding as DecodingError {
            throw NetworkError.decodingFailed(decoding)
        } catch {
            throw NetworkError.transportError(error)
        }
    }

    // MARK: - Mapping

    private func map(_ dto: MerchantDTO) -> MerchantModel? {
        guard let id = dto.id else { return nil }
        let name = dto.name ?? dto.english_name ?? ""
        let logo = dto.image_url ?? ""
        let tags = dto.tag ?? []
        let rating: Double = {
            if let s = dto.rating, let d = Double(s) { return d }
            return 0.0
        }()
        return MerchantModel(id: id, name: name, logo: logo, tags: tags, rating: rating)
    }
}

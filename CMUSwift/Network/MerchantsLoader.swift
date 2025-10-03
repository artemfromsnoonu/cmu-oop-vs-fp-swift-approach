import Foundation

public protocol MerchantsLoader {
    /// Loads merchants from the network.
    /// - Returns: An array of MerchantModel.
    func loadMerchants() async throws -> [MerchantModel]
}

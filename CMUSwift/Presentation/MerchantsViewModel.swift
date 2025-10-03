//
//  MerchantsViewModel.swift
//  CMUSwift
//
//  Created by Assistant on 03.10.2025.
//

import Foundation
import Observation

@MainActor
@Observable
final class MerchantsViewModel {
    // UI state
    var isLoading: Bool = false
    var errorMessage: String?
    
    // Dependencies
    var merchantsManager: MerchantsSwiftImpl
    private let loader: MerchantsNetworkLoader
    
    init(
        merchantsManager: MerchantsSwiftImpl? = nil,
        loader: MerchantsNetworkLoader? = nil
    ) {
        self.merchantsManager = merchantsManager ?? MerchantsSwiftImpl(merchants: [])
        self.loader = loader ?? MerchantsNetworkLoader()
    }
    
    func loadMerchantsIfNeeded() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        do {
            let fetched = try await loader.loadMerchants()
            self.merchantsManager = MerchantsSwiftImpl(merchants: fetched)
            isLoading = false
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            isLoading = false
        }
    }
}


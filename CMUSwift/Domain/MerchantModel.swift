import Combine

public struct MerchantModel {
    public let id: Int
    public let name: String
    public let logo: String
    public let tags: [String]
    public let rating: Double
}

public protocol MerchantRule {
    func matches(_ m: MerchantModel) -> Bool
}


fileprivate struct AnyTagRule: MerchantRule {
    let selectedTags: Set<String>
    func matches(_ m: MerchantModel) -> Bool {
        m.tags.contains(where: { selectedTags.contains($0) })
    }
}

fileprivate struct AllTagsRule: MerchantRule {
    let selectedTags: Set<String>
    func matches(_ m: MerchantModel) -> Bool {
        Set(m.tags).isSuperset(of: selectedTags)
    }
}

open class MerchantsSwiftImpl: ObservableObject {

    // Internal state (mutation is possible)
    @Published public private(set) var selectedMerchants: [MerchantModel] = []
    @Published public private(set) var selectedTags: Set<String> = [] {
        didSet { recomputeDerived() }
    }
    @Published public private(set) var allTags: Set<String> = []
    
    private var merchants: [MerchantModel] {
        didSet { recomputeDerived() }
    }

    public init(merchants: [MerchantModel]) {
        self.merchants = merchants
        recomputeDerived()
    }

    public func add(merchant: MerchantModel) {
        merchants.append(merchant)
    }

    public func toggleTag(tag: String) {
        let insertResult = selectedTags.insert(tag)
        if insertResult.inserted == false {
            selectedTags.remove(tag)
        }
    }

    public func clearSelectedTags() {
        selectedTags.removeAll()
    }

    // Extensibility via strategy pattern
    public func filterWith(rule: MerchantRule) -> [MerchantModel] {
        merchants.filter {
            rule.matches($0)
        }
    }

    // MARK: - Private helpers

    private func recomputeDerived() {
        allTags = Set(merchants.flatMap { $0.tags })
        if selectedTags.isEmpty {
            selectedMerchants = merchants
        } else {
            let rule = makeRule(for: selectedTags)
            selectedMerchants = merchants.filter { includes(merchant: $0, rule: rule) }
        }
    }

    open func makeRule(for selectedTags: Set<String>) -> MerchantRule {
        AnyTagRule(selectedTags: selectedTags)
    }

    open func includes(merchant: MerchantModel, rule: MerchantRule) -> Bool {
        rule.matches(merchant)
    }
}

public final class MerchantsAllFilterImpl: MerchantsSwiftImpl {
    public override func makeRule(for selectedTags: Set<String>) -> MerchantRule {
        AllTagsRule(selectedTags: selectedTags)
    }
}

public struct RatingGreaterThanRule: MerchantRule {
    public let minimumRating: Double
    
    public init(minimumRating: Double) {
        self.minimumRating = minimumRating
    }
    
    public func matches(_ m: MerchantModel) -> Bool {
        m.rating > minimumRating
    }
}

public final class MerchantsHighRaringFilterImpl: MerchantsSwiftImpl {
    public override func makeRule(for selectedTags: Set<String>) -> MerchantRule {
        RatingGreaterThanRule(minimumRating: 5.0)
    }
}

import Testing
@testable import CMUSwift

// MARK: - Test helpers
private extension Array where Element == MerchantModel {
    static var fixtures: [MerchantModel] {
        return [
            MerchantModel(
                id: 1,
                name: "Alpha Cafe",
                logo: "alpha.png",
                tags: ["Coffee", "Bakery"],
                rating: 4.5
            ),
            MerchantModel(
                id: 2,
                name: "Beta Tea House",
                logo: "beta.png",
                tags: ["Tea", "Bakery"],
                rating: 5.1
            ),
            MerchantModel(
                id: 3,
                name: "Gamma Roasters",
                logo: "gamma.png",
                tags: ["Coffee", "Wi‑Fi"],
                rating: 5.0
            ),
            MerchantModel(
                id: 4,
                name: "Delta Lounge",
                logo: "delta.png",
                tags: ["Wi‑Fi"],
                rating: 5.2
            )
        ]
    }
}

private struct NameContainsRule: MerchantRule {
    let needle: String
    func matches(_ m: MerchantModel) -> Bool { m.name.contains(needle) }
}

// MARK: - Base state
@Suite("MerchantsSwiftImpl base behavior")
struct MerchantsSwiftImplBaseTests {

    @Test
    func initialState_hasNoSelectedTags() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        #expect(sut.selectedTags.isEmpty)
    }

    @Test
    func initialState_selectedMerchantsEqualsAll() {
        let data = [MerchantModel].fixtures
        let sut = MerchantsSwiftImpl(merchants: data)
        #expect(sut.selectedMerchants.count == data.count)
    }

    @Test
    func initialState_allTagsComputed() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        #expect(sut.allTags == Set(["Coffee", "Bakery", "Tea", "Wi‑Fi"]))
    }
}

// MARK: - Any-tag filtering (default)
@Suite("MerchantsSwiftImpl any-tag filtering")
struct MerchantsSwiftImplAnyTagFilteringTests {

    @Test
    func oneTag_coffee_selects1and3() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        #expect(sut.selectedTags == ["Coffee"]) 
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 3]))
    }

    @Test
    func twoTags_coffeePlusBakery_selects1_2_3() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        sut.toggleTag(tag: "Bakery")
        #expect(sut.selectedTags == ["Coffee", "Bakery"]) 
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 2, 3]))
    }

    @Test
    func removeCoffee_leavingBakery_selects1_2() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        sut.toggleTag(tag: "Bakery")
        sut.toggleTag(tag: "Coffee") // remove Coffee
        #expect(sut.selectedTags == ["Bakery"]) 
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 2]))
    }

    @Test
    func clearSelectedTags_returnsAll() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        sut.clearSelectedTags()
        #expect(sut.selectedTags.isEmpty)
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 2, 3, 4]))
    }
}

// MARK: - Add / clear behaviors
@Suite("MerchantsSwiftImpl add & clear behaviors")
struct MerchantsSwiftImplAddAndClearTests {

    @Test
    func addMerchant_updatesAllTags() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Tea")
        let newcomer = MerchantModel(id: 5, name: "Omega Organic", logo: "omega.png", tags: ["Organic"], rating: 4.9)
        sut.add(merchant: newcomer)
        #expect(sut.allTags.contains("Organic"))
    }

    @Test
    func addMerchant_doesNotChangeFilteredSelectionWhenNoMatch() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Tea")
        let newcomer = MerchantModel(id: 5, name: "Omega Organic", logo: "omega.png", tags: ["Organic"], rating: 4.9)
        sut.add(merchant: newcomer)
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([2]))
    }

    @Test
    func clearSelectedTags_afterAddingMerchant_returnsAll() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Tea")
        let newcomer = MerchantModel(id: 5, name: "Omega Organic", logo: "omega.png", tags: ["Organic"], rating: 4.9)
        sut.add(merchant: newcomer)
        sut.clearSelectedTags()
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 2, 3, 4, 5]))
    }
}

// MARK: - Custom rule filtering
@Suite("MerchantsSwiftImpl custom rule filtering")
struct MerchantsSwiftImplCustomRuleTests {

    @Test
    func filterWith_customRule_alphaOnly() {
        let sut = MerchantsSwiftImpl(merchants: .fixtures)
        let onlyAlpha = sut.filterWith(rule: NameContainsRule(needle: "Alpha"))
        #expect(onlyAlpha.count == 1)
        #expect(onlyAlpha.first?.id == 1)
    }
}

// MARK: - All-tags override subclass
@Suite("MerchantsAllFilterImpl overrides makeRule to require ALL tags")
struct MerchantsAllFilterImplTests {

    @Test
    func oneTag_coffee_selects1and3() {
        let sut = MerchantsAllFilterImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 3]))
    }

    @Test
    func twoTags_coffeeAndBakery_requiresBoth_selects1Only() {
        let sut = MerchantsAllFilterImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        sut.toggleTag(tag: "Bakery")
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1]))
    }

    @Test
    func threeTags_coffeeBakeryWifi_selectsNone() {
        let sut = MerchantsAllFilterImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        sut.toggleTag(tag: "Bakery")
        sut.toggleTag(tag: "Wi‑Fi")
        #expect(sut.selectedMerchants.isEmpty)
    }
}

// MARK: - High-rating override subclass
@Suite("MerchantsHighRaringFilterImpl uses rating rule when any tag is selected")
struct MerchantsHighRatingFilterImplTests {

    @Test
    func noTags_returnsAll() {
        let sut = MerchantsHighRaringFilterImpl(merchants: .fixtures)
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 2, 3, 4]))
    }

    @Test
    func selectAnyTag_filtersByRatingGreaterThanFive() {
        let sut = MerchantsHighRaringFilterImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([2, 4]))
    }

    @Test
    func addingMoreTags_keepsRatingOnlyBehavior() {
        let sut = MerchantsHighRaringFilterImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        sut.toggleTag(tag: "Bakery")
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([2, 4]))
    }

    @Test
    func clearingTags_returnsAll() {
        let sut = MerchantsHighRaringFilterImpl(merchants: .fixtures)
        sut.toggleTag(tag: "Coffee")
        sut.clearSelectedTags()
        #expect(Set(sut.selectedMerchants.map { $0.id }) == Set([1, 2, 3, 4]))
    }
}

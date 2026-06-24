import XCTest
@testable import LeBocal

/// A seedable RNG so weighted draws are deterministic in tests.
private struct SeededRNG: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        // xorshift64*
        state ^= state >> 12
        state ^= state << 25
        state ^= state >> 27
        return state &* 0x2545F4914F6CDD1D
    }
}

final class PigeTests: XCTestCase {

    func testEmptyDrawReturnsNil() {
        var rng = SeededRNG(seed: 1)
        let result = Pige.tirer([Int](), weight: { _ in 1 }, using: &rng)
        XCTAssertNil(result)
    }

    func testSingleItemAlwaysDrawn() {
        var rng = SeededRNG(seed: 42)
        let result = Pige.tirer([7], weight: { _ in 1 }, using: &rng)
        XCTAssertEqual(result, 7)
    }

    func testUniformDrawHitsEveryItem() {
        var rng = SeededRNG(seed: 99)
        let items = [1, 2, 3, 4, 5]
        var seen = Set<Int>()
        for _ in 0..<500 {
            if let v = Pige.tirer(items, weight: { _ in 1 }, using: &rng) {
                seen.insert(v)
            }
        }
        XCTAssertEqual(seen, Set(items), "Every item should be drawable under uniform weights.")
    }

    func testWeightingDisabledIsFlat() {
        XCTAssertEqual(Pige.poids(joursDAttente: 0, weightOlder: false), 1)
        XCTAssertEqual(Pige.poids(joursDAttente: 300, weightOlder: false), 1)
    }

    func testOlderIdeasWeighMoreButGently() {
        let fresh = Pige.poids(joursDAttente: 0, weightOlder: true)
        let week = Pige.poids(joursDAttente: 7, weightOlder: true)
        let year = Pige.poids(joursDAttente: 365, weightOlder: true)

        XCTAssertEqual(fresh, 1, accuracy: 0.0001, "A brand-new idea keeps the base weight of 1.")
        XCTAssertGreaterThan(week, fresh)
        XCTAssertGreaterThan(year, week)
        // Logarithmic, so a year-old idea is only a handful of times more likely, not 365×.
        XCTAssertLessThan(year, 8, "Weighting must stay gentle (logarithmic).")
    }

    func testWeightedDrawFavoursOldOverManyTrials() {
        var rng = SeededRNG(seed: 7)
        // One very old idea among many fresh ones.
        struct Item { let id: Int; let jours: Int }
        let items = [Item(id: 0, jours: 400)] + (1...9).map { Item(id: $0, jours: 0) }

        var oldWins = 0
        let trials = 4000
        for _ in 0..<trials {
            if let pick = Pige.tirer(items, weight: {
                Pige.poids(joursDAttente: $0.jours, weightOlder: true)
            }, using: &rng) {
                if pick.id == 0 { oldWins += 1 }
            }
        }
        // Under flat weights the old idea would win ~1/10 = 10%. Weighting should clearly lift it.
        let rate = Double(oldWins) / Double(trials)
        XCTAssertGreaterThan(rate, 0.15, "The old idea should win more often than the flat 10%.")
        // But not dominate — every fresh idea must still get real chances.
        XCTAssertLessThan(rate, 0.6, "Weighting stays gentle; fresh ideas keep meaningful odds.")
    }

    func testIdeeDoneState() {
        let idee = Idee(texte: "  essayer le kimchi  ")
        XCTAssertEqual(idee.texte, "essayer le kimchi", "Text is trimmed on init.")
        XCTAssertTrue(idee.estDansLeBocal)
        idee.dateFaite = .now
        XCTAssertFalse(idee.estDansLeBocal)
    }

    func testGraineInRange() {
        for _ in 0..<200 {
            let g = Idee(texte: "x").graine
            XCTAssertGreaterThanOrEqual(g, 0)
            XCTAssertLessThanOrEqual(g, 1)
        }
    }
}

import Foundation

/// The draw. Pure, deterministic-given-a-RNG logic so it can be unit-tested without
/// SwiftData. Picks exactly ONE idea from the jar, optionally weighting toward older ones
/// so nothing rots forever.
enum Pige {

    /// Weight an idea gets in the draw. Older ideas weigh more, but gently — a logarithmic
    /// curve so a 200-day-old idea isn't 200× more likely than a fresh one, just a few times
    /// more likely. Every idea always keeps a base weight of 1 so even brand-new ones can win.
    static func poids(joursDAttente: Int, weightOlder: Bool) -> Double {
        guard weightOlder else { return 1 }
        return 1 + log(1 + Double(max(0, joursDAttente)))
    }

    /// Draw one item from `items` using `weight`. Returns nil only if the collection is empty.
    /// `rng` is injectable so tests are deterministic.
    static func tirer<T>(
        _ items: [T],
        weight: (T) -> Double,
        using rng: inout some RandomNumberGenerator
    ) -> T? {
        guard !items.isEmpty else { return nil }
        let weights = items.map { max(0.000_001, weight($0)) }
        let total = weights.reduce(0, +)
        var roll = Double.random(in: 0..<total, using: &rng)
        for (item, w) in zip(items, weights) {
            roll -= w
            if roll < 0 { return item }
        }
        return items.last
    }

    /// Convenience using the system RNG.
    static func tirer<T>(_ items: [T], weight: (T) -> Double) -> T? {
        var rng = SystemRandomNumberGenerator()
        return tirer(items, weight: weight, using: &rng)
    }
}

import Foundation
import SwiftData

/// One idea flung into the jar. The whole philosophy: no tags, no folders, no due dates.
/// Just a line of text, when it landed, and whether you've done it.
@Model
final class Idee {
    /// The idea itself, one line.
    var texte: String

    /// When it was flung into the jar.
    var dateAjout: Date

    /// Set when the idea is marked "Fait!" — nil while it still lives in the jar.
    var dateFaite: Date?

    /// A stable random seed (0…1) used to deterministically place and tilt the note inside
    /// the glass, so the pile doesn't reshuffle on every redraw.
    var graine: Double

    init(texte: String, dateAjout: Date = .now) {
        self.texte = texte.trimmingCharacters(in: .whitespacesAndNewlines)
        self.dateAjout = dateAjout
        self.dateFaite = nil
        self.graine = Double.random(in: 0...1)
    }

    /// True while the idea still sits in the jar, waiting to be drawn.
    var estDansLeBocal: Bool { dateFaite == nil }

    /// How many whole days the idea has been waiting (used for gentle weighting toward
    /// older ideas so nothing rots forever).
    var joursDAttente: Int {
        max(0, Calendar.current.dateComponents([.day], from: dateAjout, to: .now).day ?? 0)
    }
}

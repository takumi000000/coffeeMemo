import Foundation
import SwiftData

enum RoastLevel: String, CaseIterable, Codable, Identifiable {
    case light
    case mediumLight
    case medium
    case mediumDark
    case dark

    var id: String { rawValue }

    var localizedName: String {
        NSLocalizedString("roast.\(rawValue)", comment: "Roast level")
    }
}

@Model
final class CoffeeEntry {
    var beanName: String
    var countryID: String
    var consumedAt: Date
    var roastValue: String
    var storeName: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \PhotoAsset.entry)
    var photos: [PhotoAsset]

    init(
        beanName: String,
        countryID: String,
        consumedAt: Date,
        roast: RoastLevel,
        storeName: String = ""
    ) {
        self.beanName = beanName
        self.countryID = countryID
        self.consumedAt = consumedAt
        roastValue = roast.rawValue
        self.storeName = storeName
        createdAt = .now
        updatedAt = .now
        photos = []
    }

    var roast: RoastLevel {
        get { RoastLevel(rawValue: roastValue) ?? .medium }
        set { roastValue = newValue.rawValue }
    }

    var orderedPhotos: [PhotoAsset] {
        photos.sorted { $0.sortOrder < $1.sortOrder }
    }
}

@Model
final class PhotoAsset {
    var id: UUID
    var filename: String
    var sortOrder: Int
    var createdAt: Date
    var entry: CoffeeEntry?

    init(filename: String, sortOrder: Int, entry: CoffeeEntry?) {
        id = UUID()
        self.filename = filename
        self.sortOrder = sortOrder
        createdAt = .now
        self.entry = entry
    }
}

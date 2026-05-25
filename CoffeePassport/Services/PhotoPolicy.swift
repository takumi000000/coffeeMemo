import Foundation

enum PhotoPolicy {
    static let freeLimit = 2
    static let premiumLimit = 10

    static func maximumCount(isPremium: Bool) -> Int {
        isPremium ? premiumLimit : freeLimit
    }

    static func canAddPhoto(currentCount: Int, isPremium: Bool) -> Bool {
        currentCount < maximumCount(isPremium: isPremium)
    }
}

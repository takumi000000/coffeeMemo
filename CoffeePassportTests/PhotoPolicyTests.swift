import XCTest
@testable import CoffeePassport

final class PhotoPolicyTests: XCTestCase {
    func testFreeEntryAllowsTwoPhotosOnly() {
        XCTAssertTrue(PhotoPolicy.canAddPhoto(currentCount: 0, isPremium: false))
        XCTAssertTrue(PhotoPolicy.canAddPhoto(currentCount: 1, isPremium: false))
        XCTAssertFalse(PhotoPolicy.canAddPhoto(currentCount: 2, isPremium: false))
    }

    func testPremiumEntryAllowsTenPhotosOnly() {
        XCTAssertTrue(PhotoPolicy.canAddPhoto(currentCount: 9, isPremium: true))
        XCTAssertFalse(PhotoPolicy.canAddPhoto(currentCount: 10, isPremium: true))
    }

    func testLapsedSubscriberCannotAddWhileAboveFreeLimit() {
        XCTAssertFalse(PhotoPolicy.canAddPhoto(currentCount: 3, isPremium: false))
        XCTAssertFalse(PhotoPolicy.canAddPhoto(currentCount: 2, isPremium: false))
        XCTAssertTrue(PhotoPolicy.canAddPhoto(currentCount: 1, isPremium: false))
    }
}

import XCTest
@testable import CoffeePassport

final class CountryCatalogTests: XCTestCase {
    func testLaunchCatalogContainsTenUniqueCountries() {
        XCTAssertEqual(CountryCatalog.all.count, 10)
        XCTAssertEqual(Set(CountryCatalog.all.map(\.id)).count, 10)
    }

    func testEveryCountryHasValidRepresentativeCoordinateAndImageName() {
        for country in CountryCatalog.all {
            XCTAssertTrue((-90...90).contains(country.latitude))
            XCTAssertTrue((-180...180).contains(country.longitude))
            XCTAssertFalse(country.imageName.isEmpty)
        }
    }

    func testCatalogContentIsVersioned() {
        XCTAssertEqual(CountryCatalog.contentVersion, "2026.Q2")
    }
}

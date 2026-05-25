import CoreLocation
import Foundation

struct OriginCountry: Identifiable, Hashable {
    let id: String
    let latitude: Double
    let longitude: Double
    let imageName: String

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var name: String {
        NSLocalizedString("country.\(id).name", comment: "Country name")
    }

    var guideTitle: String {
        NSLocalizedString("country.\(id).title", comment: "Guide title")
    }

    var coffeeGuide: String {
        NSLocalizedString("country.\(id).coffee", comment: "Coffee origin guide")
    }

    var travelGuide: String {
        NSLocalizedString("country.\(id).travel", comment: "Travel guide")
    }
}

enum CountryCatalog {
    static let contentVersion = "2026.Q2"

    static let all: [OriginCountry] = [
        OriginCountry(id: "BR", latitude: -14.2350, longitude: -51.9253, imageName: "country_brazil"),
        OriginCountry(id: "CO", latitude: 4.5709, longitude: -74.2973, imageName: "country_colombia"),
        OriginCountry(id: "ET", latitude: 9.1450, longitude: 40.4897, imageName: "country_ethiopia"),
        OriginCountry(id: "GT", latitude: 15.7835, longitude: -90.2308, imageName: "country_guatemala"),
        OriginCountry(id: "KE", latitude: -0.0236, longitude: 37.9062, imageName: "country_kenya"),
        OriginCountry(id: "CR", latitude: 9.7489, longitude: -83.7534, imageName: "country_costarica"),
        OriginCountry(id: "ID", latitude: -0.7893, longitude: 113.9213, imageName: "country_indonesia"),
        OriginCountry(id: "RW", latitude: -1.9403, longitude: 29.8739, imageName: "country_rwanda"),
        OriginCountry(id: "PA", latitude: 8.5380, longitude: -80.7821, imageName: "country_panama"),
        OriginCountry(id: "JM", latitude: 18.1096, longitude: -77.2975, imageName: "country_jamaica")
    ]

    static func country(id: String) -> OriginCountry {
        all.first { $0.id == id } ?? all[0]
    }
}

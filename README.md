# Coffee Passport

An iPhone coffee journal built with SwiftUI, SwiftData, MapKit, and StoreKit 2.

## Requirements

- Xcode 16 or later
- iOS 17 or later
- An Apple Developer account for device purchases and App Store configuration

## Run Locally

1. Open `CoffeePassport.xcodeproj` in Xcode.
2. Select the `CoffeePassport` scheme and an iPhone simulator.
3. Run the app. The shared scheme uses `CoffeePassport/Resources/CoffeePassport.storekit` for local Premium purchase testing.

## Release Setup

- Replace the placeholder bundle identifier `com.example.CoffeePassport` with the registered App ID.
- Create an auto-renewable monthly subscription in App Store Connect using product ID `coffee_passport_premium_monthly`.
- Choose JPY 100/month when available, or the nearest available price above JPY 100.
- Configure the subscription group display names and review notes to describe quarterly guide additions.
- Publish hosted privacy policy and terms URLs in App Store Connect before submission; in-app Japanese and English copies are included.

## Included MVP

- Local SwiftData journal entries and locally stored compressed photos.
- Ten selectable origin countries and animated MapKit origin view.
- Free limit of two photos per entry; active Premium limit of ten.
- StoreKit 2 entitlement checking, purchase, restore, and management entry points.
- Offline Premium guides in Japanese and English, versioned as `2026.Q2`, with original bundled SVG artwork.

# NestPG for iPhone

NestPG is a standalone SwiftUI prototype for PG supervisors. The SvelteKit dashboard stays at the repository root. The two apps build independently.

## Run in Xcode

1. On a Mac with Xcode 15 or later, open `ios/NestPG.xcodeproj`.
2. Choose the NestPG scheme and an iPhone simulator running iOS 17 or later.
3. Press Command-R. For a physical device, select your signing team and replace the example bundle identifier in Signing & Capabilities.

## Try a check-in

On a fresh install, select **3rd Floor**, tap **Vacant** in Room 303, enter a sample name and tap **Add tenant**. The room should show **Full**, with 3 vacancies on the floor and 11 across the property. Tap the new occupant, then **Check out** and **Confirm check-out** to restore the original counts.

## Demo data

Use synthetic names only. The app starts with 36 beds in 12 rooms at a sample property. On iOS, edits persist locally in UserDefaults. Deleting the app and reinstalling restores the demo. The Cloud preview resets when reloaded.

This version has no shared backend or dashboard sync. Its sample rents are monthly amounts in rupees for display. The web dashboard's API contract is unchanged.

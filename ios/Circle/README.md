# Circle

Native iOS prototype for small groups that share glanceable updates through Home Screen widgets. The first feature is Book Club.

Circle is a separate Xcode project. It does not change the Family Table web app.

## Requirements

- Xcode 15 or later (iOS 17 SDK or later)
- An iPhone Simulator

## Open and run

1. Open `ios/Circle/Circle.xcodeproj` in Xcode.
2. Select the **Circle** scheme.
3. Choose an iPhone Simulator.
4. Press Run.

The app seeds two clubs on first launch, including **Evelyn Hugo Book Club** reading *The Seven Husbands of Evelyn Hugo*. You are signed in locally as Sophie.

## Demo the widgets

1. Run the app once so the App Group store is seeded.
2. Go to the Home Screen, long-press, tap **Edit** → **Add Widget**.
3. Search for **Circle** and add the **Book Club** widget in Small and Medium sizes.
4. Change progress in the app. The widget reloads from shared local data.
5. Tap a widget to open that club’s detail screen.

Invite code for the club you can join: `NIGHTREAD`.

## Data

All data is local. The app and widget extension share JSON in the App Group `group.app.circle.ios`. There is no backend and no network image loading. Book covers are drawn in SwiftUI.

## Targets

- **Circle** — SwiftUI app
- **CircleWidget** — WidgetKit extension (Small and Medium)

# SubCalDemo — Spiral Subscription Calendar Interaction

An iOS SwiftUI recreation of the spiral-bound subscription calendar interaction (`December 2026 → January 2027`).

## Highlights

- **Physical 3D Paper-Curl Page Turn**: Pure SwiftUI `Animatable` cylindrical paper roll peeling upward toward the top spiral binding rings, complete with curved specular/Lambert paper shading, organic mid-curl tilt, and a live cast shadow onto the newly revealed month underneath — zero external dependencies or Metal toolchain required.
- **Interactive & Tap-Driven Flipping**: Tap `<` / `>` on the calendar header or drag directly upward/downward on the calendar card for live finger-tracked paper curling with spring settle & haptic feedback.
- **Odometer Currency Roll**: Smooth vertical digit transition (`$58.97 → $73.96`) paired with subtitle crossfade (`Remaining this month → Due in January`) via SwiftUI `.contentTransition(.numericText(value:))`.
- **Spiral-Bound Desk Calendar & Crisp Vector Icons**: 12 metallic 3D binding rings with punched holes, Monday-first Gregorian grid, paid vs. upcoming states, and pure SwiftUI vector icons (Notion, Google One, Spotify, Figma, Dropbox, Netflix).
- **Soft-Fade Upcoming List**: Sortable (`By date` / `By price`) renewal list with a top-edge fade mask and one-tap reference sequence replay (`<` button or `(i)` info sheet).
- **iPhone & iPhone Duo Ready**: Built with native `AdaptiveLayoutContext` and `.adaptiveSceneContainer()` for standard iPhone and iPhone Duo portrait/landscape layouts.

## Requirements

- Xcode 16+ / Swift 6
- iOS 18.0+

## Build & Run

Open `SubCalDemo.xcodeproj` in Xcode and run the `SubCalDemo` scheme on any iPhone simulator or device.

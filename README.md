# MyAnime

A Flutter anime app built on the [Kitsu API](https://kitsu.app/api/edge), based on the
[Section 7 repository](https://github.com/Atef-Mousa/flutter-course-section-7).

Packages: `dio`, `go_router`, `shared_preferences` (no state management package).

## Features

- Sign up / log in / log out with several local accounts (practice only: passwords in
  `shared_preferences` are **not** safe).
- Anime grid with 20 per page, infinite scroll, pull to refresh, All / Upcoming filter.
- Search with `filter[text]`.
- Favourites per user, saved by anime ID.
- Clear error messages (from `errors[0].detail` when the server sends one) and Retry.
- Safe model: `N/A` rating, image placeholder, `No description`.

## Screenshots

| Login | Home | Favourites |
| --- | --- | --- |
| ![Login](screenshots/login.png) | ![Home](screenshots/home.png) | ![Favourites](screenshots/favourites.png) |

## Project structure

```text
lib/
├── main.dart, router.dart
├── api/       api_client.dart, api_exception.dart
├── models/    anime.dart, anime_page.dart
├── services/  anime_service.dart, auth_service.dart, favourites_service.dart
├── pages/     login_page.dart, home_page.dart, favourites_page.dart
└── widgets/   anime_card.dart, anime_grid_delegate.dart, app_drawer.dart, error_view.dart
```

## Run

```bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk
```

## Note: favourites and the page limit

All favourites are loaded with one `filter[id]=1,5,11` request. Kitsu returns 20 items at most
per request, so a user with more than 20 favourites needs one request per group of 20
(never one per anime).

## A6: The release build

The `INTERNET` permission was missing from `android/app/src/main/AndroidManifest.xml`.
The debug build worked because `android/app/src/debug/AndroidManifest.xml` already declares it:
Flutter needs it there for hot reload and the debugger, and it is merged only into debug builds.
The release build does not include that file, so it had no network access.
I added the permission to the main manifest.

## Part C: Spot the problem

Both tests were done with Home and Favourites as normal `GoRoute` pages (no `ShellRoute`).

**1. Test 1 (`context.go`): why was the heart on Home updated?**
`go` replaces the page stack, so Home was removed when Favourites opened.
Going back with `go("/home")` created a new Home, and its `initState` read the saved favourites again.
The console printed `Home: initState` a second time.

**2. Test 2 (`push` / `pop`): why is the heart still filled?**
`push` puts Favourites on top of Home, and Home stays alive underneath with its old `_favouriteIds`.
`pop` only removes the top page. Nobody called `setState` on Home, so it kept showing the old value.
The console did not print `Home: initState` again.

**3. Which screen is correct?**
Favourites is correct: it changed the saved list and its own state, so it matches `shared_preferences`.
Home shows an old copy: it read the IDs once into memory and was never told that they changed.

**4. The fix with what we know**
Home waits for the pushed page, then reads the IDs again:
`await context.push("/fav"); if (!mounted) return; setState(...)`.
It works, but every screen that opens Favourites must remember to do it. It also works only with `push`,
it only runs when the user comes back, and one screen has to know what another screen may change.

**5. Would it work with 10 screens?**
Not well. Each screen would need its own copy of the favourites and its own reload code or callbacks,
and forgetting one gives a stale screen again. We need one shared source of truth that notifies every
screen that listens to it. That is what state management solves.

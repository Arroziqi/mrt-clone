# Lajur: a train ticketing app in Flutter and BLoC

[![CI](https://github.com/Arroziqi/mrt-clone/actions/workflows/ci.yml/badge.svg)](https://github.com/Arroziqi/mrt-clone/actions/workflows/ci.yml)

**[Live demo and overview](https://arroziqi.github.io/mrt-clone/)** · [Demo in full screen](https://arroziqi.github.io/mrt-clone/demo/) · [Backend repository](https://github.com/Arroziqi/mrt-clone-mern)

Search stations, check departures, buy a ticket with a voucher, pay, and see your history.

> **Unofficial learning project.** Not affiliated with, endorsed by or connected to MRT Jakarta or any train operator. "Lajur" is a made-up name. Tickets are not valid for travel. Never enter a real PIN or card number.

## Run it

You need Flutter 3.44.0, the version CI uses.

```bash
flutter pub get
```

**Demo mode** needs no backend, account or payment:

```bash
flutter run -d chrome --dart-define=DEMO_MODE=true
```

**Normal mode** talks to the [Express backend](https://github.com/Arroziqi/mrt-clone-mern). Start it first by following its README, then:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/v1
```

| Define | Default | Meaning |
| --- | --- | --- |
| `DEMO_MODE` | `false` | Use the in-memory API instead of the network |
| `API_BASE_URL` | `http://10.0.2.2:5000/api/v1` | Backend address. `10.0.2.2` is the host machine as seen from an Android emulator |

## How it is built

```
Widgets → BLoC / Cubit → Repositories → ApiClient (Dio) ─┬─ normal: Express API, MongoDB, Xendit
                                                         └─ demo:   DemoBackend, in memory
```

`DemoBackend` replaces Dio's HTTP adapter, so the demo runs the same widgets, BLoCs, repositories and JSON parsing as the normal build. It copies the backend's routes, fares, voucher rules and errors.

What the demo simulates:

- **Server:** data lives in memory and resets when the page reloads.
- **Sign-in:** one sample account. The phone number and PIN screens are not reachable.
- **Payment:** two buttons, one to pay and one to let the invoice expire. The app then finds the result by polling, as it does with Xendit.
- **Content:** the line, stations, timetable and promos are fictional.

| Folder | Content |
| --- | --- |
| `lib/core` | API client and token storage |
| `lib/features` | Auth, home, ticket, subscription and profile |
| `lib/demo` | Demo backend, vouchers, timetable and demo-only screens |
| `site` | Landing page, plain HTML and CSS |
| `test` | BLoC, API contract, demo and full-app tests |

## Tests

```bash
flutter test
flutter test --dart-define=DEMO_MODE=true
```

The full-app tests differ by mode, so CI runs both. Every pull request also runs the analyzer, an Android debug build and the web build. A push to `main` publishes the site to GitHub Pages.

## Known limits

- Resuming an unpaid order in normal mode needs the invoice URL, which the backend does not return yet. The app shows a message instead.
- Several menu items are placeholders, and choosing a language does not translate the app.

The bundled Inter and Overpass fonts use the SIL Open Font License.

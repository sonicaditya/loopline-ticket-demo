# Loopline

A demo train ticket app built in Flutter, using Mumbai's suburban station names.
Loopline is a made-up brand with no link to Indian Railways. Fares and payments
are samples, and tickets are not valid for travel.

## Run it

```sh
flutter create . --platforms web,android,ios --project-name loopline
flutter pub get
flutter run
```

The first command generates the platform folders, which are not in the repo. It
may also add a stock `test/widget_test.dart`; delete that file.

## Hosting

Every push to `main` runs the tests, builds the web version and deploys it to
GitHub Pages. Once per repo, set **Settings > Pages > Source** to
**GitHub Actions**.

## Where things are

- `lib/palette.dart`: brand colours
- `lib/network.dart`: stations, lines and route finding
- `lib/state.dart`: fares, tickets and the 5-minute timer
- `lib/screens/`: home, options, payment and ticket
- `lib/demo_qr.dart`: the QR code, the same for every ticket

The QR code reads "LOOPLINE DEMO TICKET. NOT VALID FOR TRAVEL." A real product
would issue a signed code per ticket and check it on a server.

# TradeX · Paper Trading App

A Flutter paper-trading application with a simulated real-time NSE equity market feed, multi-watchlist management, portfolio P&L tracking, and local persistence.

## Features

- **Live Market Overview**: Real-time simulated price feed (`250 ms` tick updates) with market breadth summary, search, sector/gainer/loser filters, and mini sparkline charts.
- **Watchlists**: Create, rename, and delete multiple watchlists, add/remove stocks via a searchable bottom sheet, drag-and-drop to reorder, and swipe to remove with undo.
- **Trade Ticket**: Intraday area chart with previous-close reference line, Buy/Sell order toggle, quantity stepper with quick-quantity presets (`1`, `5`, `10`, `25`, `Max`), and balance/holding validation.
- **Portfolio & Orders**: Total net worth card with cash balance and allocation bar, live unrealized P&L per holding, sorting (`P&L`, `Value`, `A–Z`), and executed order history persisted locally via `shared_preferences` (default starting balance: `₹1,00,000.00`).

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.9.2`)
- Platform tooling for your target device:
  - **Android**: Android Studio / Android SDK & an emulator or USB-debugging device
  - **iOS / macOS**: Xcode (macOS only)
  - **Windows / Linux / Web**: Chrome (for Web) or respective desktop C++ toolchain

Verify your environment:

```bash
flutter doctor
```

## Getting Started

1. **Install dependencies**

   ```bash
   flutter pub get
   ```

2. **List available devices**

   ```bash
   flutter devices
   ```

3. **Run the app**

   Run on the default connected device or emulator:

   ```bash
   flutter run
   ```

   Or target a specific platform/device:

   ```bash
   flutter run -d chrome      # Web
   flutter run -d windows     # Windows desktop
   flutter run -d <device-id> # Specific Android/iOS device
   ```

## Analysis & Tests

Run static analysis:

```bash
flutter analyze
```

Run widget tests:

```bash
flutter test
```

## Project Structure

```text
lib/
├── main.dart                     # App entry point and Provider setup
├── models/                       # Data models (Holding, AppOrder, Watchlist, StockMetadata)
├── services/                     # MockMarketFeed and SharedPreferences StorageService
├── state/                        # ChangeNotifier providers (Market, Watchlist, Portfolio)
└── ui/
    ├── home_page.dart            # Material 3 bottom NavigationBar shell
    ├── market/                   # MarketScreen and PriceRow
    ├── watchlist/                # WatchlistScreen
    ├── portfolio/                # PortfolioScreen, summary, holdings, and orders list
    ├── trade/                    # TradeTicket order screen
    ├── theme/                    # AppTheme, AppColors, and currency formatting
    └── widgets/                  # SparklineChart, StockAvatar, and ChangePill
```

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade/main.dart';
import 'package:trade/services/storage_service.dart';
import 'package:trade/state/market_provider.dart';
import 'package:trade/state/portfolio_provider.dart';
import 'package:trade/state/watchlist_provider.dart';

void main() {
  testWidgets('TradeApp renders Markets, Watchlists, Portfolio and opens TradeTicket',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MarketProvider()),
          ChangeNotifierProvider(create: (_) => WatchlistProvider(storage)),
          ChangeNotifierProvider(create: (_) => PortfolioProvider(storage)),
        ],
        child: const TradeApp(),
      ),
    );

    expect(find.text('Markets'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('Market Breadth'), findsOneWidget);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Watchlists'), findsOneWidget);

    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('TOTAL NET WORTH'), findsOneWidget);
    expect(find.text('No holdings yet'), findsOneWidget);

    await tester.tap(find.text('Market'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RELIANCE'));
    await tester.pumpAndSettle();

    expect(find.text('MARKET PRICE'), findsOneWidget);
    expect(find.text('BUY'), findsOneWidget);
    expect(find.text('SELL'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

class MockMarketFeed {
  static const List<String> symbols = [
    'RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK',
    'SBIN', 'ITC', 'LT', 'BHARTIARTL', 'AXISBANK'
  ];

  final Map<String, double> prevCloses = {
    'RELIANCE': 2500.0,
    'TCS': 3500.0,
    'INFY': 1500.0,
    'HDFCBANK': 1600.0,
    'ICICIBANK': 1000.0,
    'SBIN': 600.0,
    'ITC': 450.0,
    'LT': 2900.0,
    'BHARTIARTL': 950.0,
    'AXISBANK': 1050.0,
  };

  final Map<String, ValueNotifier<double>> prices = {};
  final Map<String, List<double>> priceHistory = {};

  static const int _maxHistoryLength = 40;

  Timer? _timer;
  final Random _random = Random();

  MockMarketFeed() {
    for (var symbol in symbols) {
      final base = prevCloses[symbol]!;
      final seedHistory = <double>[base];
      double current = base;
      for (int i = 0; i < 18; i++) {
        double movePercent = (_random.nextDouble() - 0.49) * 0.004;
        current = ((current * (1 + movePercent)) * 100).roundToDouble() / 100;
        seedHistory.add(current);
      }
      priceHistory[symbol] = seedHistory;
      prices[symbol] = ValueNotifier(current);
    }
  }

  void start({int tickIntervalMs = 250}) {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: tickIntervalMs), (timer) {
      // update randomly
      int numToUpdate = _random.nextInt(6) + 1;
      List<String> toUpdate = symbols.toList()..shuffle(_random);
      for (int i = 0; i < numToUpdate; i++) {
        String sym = toUpdate[i];
        double current = prices[sym]!.value;
        double movePercent = (_random.nextDouble() - 0.5) * 0.005; // -0.25% to +0.25%
        double newPrice = current * (1 + movePercent);
        newPrice = (newPrice * 100).roundToDouble() / 100;
        if (newPrice != current) {
          final history = priceHistory[sym]!;
          history.add(newPrice);
          if (history.length > _maxHistoryLength) {
            history.removeAt(0);
          }
          prices[sym]!.value = newPrice;
        }
      }
    });
  }

  void stop() {
    _timer?.cancel();
  }
}

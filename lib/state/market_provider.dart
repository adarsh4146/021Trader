import 'package:flutter/foundation.dart';
import '../services/mock_market_feed.dart';

class MarketProvider extends ChangeNotifier {
  final MockMarketFeed _feed = MockMarketFeed();

  MockMarketFeed get feed => _feed;

  void startFeed() {
    _feed.start();
  }

  void stopFeed() {
    _feed.stop();
  }
}

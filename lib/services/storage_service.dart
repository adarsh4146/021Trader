import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/watchlist.dart';
import '../models/holding.dart';
import '../models/order.dart';

class StorageService {
  static const String _keyWatchlists = 'watchlists';
  static const String _keyHoldings = 'holdings';
  static const String _keyOrders = 'orders';
  static const String _keyBalance = 'balance';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<Watchlist> getWatchlists() {
    final String? data = _prefs.getString(_keyWatchlists);
    if (data == null) {
      return [Watchlist(id: '1', name: 'My Watchlist', symbols: [])];
    }
    Iterable l = json.decode(data);
    return List<Watchlist>.from(l.map((model) => Watchlist.fromJson(model)));
  }

  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    await _prefs.setString(_keyWatchlists, json.encode(watchlists.map((w) => w.toJson()).toList()));
  }

  List<Holding> getHoldings() {
    final String? data = _prefs.getString(_keyHoldings);
    if (data == null) return [];
    Iterable l = json.decode(data);
    return List<Holding>.from(l.map((model) => Holding.fromJson(model)));
  }

  Future<void> saveHoldings(List<Holding> holdings) async {
    await _prefs.setString(_keyHoldings, json.encode(holdings.map((h) => h.toJson()).toList()));
  }

  List<AppOrder> getOrders() {
    final String? data = _prefs.getString(_keyOrders);
    if (data == null) return [];
    Iterable l = json.decode(data);
    return List<AppOrder>.from(l.map((model) => AppOrder.fromJson(model)));
  }

  Future<void> saveOrders(List<AppOrder> orders) async {
    await _prefs.setString(_keyOrders, json.encode(orders.map((o) => o.toJson()).toList()));
  }

  double getBalance() {
    return _prefs.getDouble(_keyBalance) ?? 100000.0;
  }

  Future<void> saveBalance(double balance) async {
    await _prefs.setDouble(_keyBalance, balance);
  }
}

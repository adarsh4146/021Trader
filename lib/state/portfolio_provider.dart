import 'package:flutter/foundation.dart';
import '../models/holding.dart';
import '../models/order.dart';
import '../services/storage_service.dart';

class PortfolioProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Holding> _holdings = [];
  List<AppOrder> _orders = [];
  double _balance = 0;

  PortfolioProvider(this._storage) {
    _holdings = _storage.getHoldings();
    _orders = _storage.getOrders();
    _balance = _storage.getBalance();
  }

  List<Holding> get holdings => _holdings;
  List<AppOrder> get orders => _orders;
  double get balance => _balance;

  String placeOrder(String symbol, OrderSide side, int quantity, double price) {
    double value = quantity * price;

    if (side == OrderSide.buy) {
      if (_balance < value) return "Insufficient balance";
      _balance -= value;
      _updateHolding(symbol, quantity, price, true);
    } else {
      int heldQty = _holdings.where((h) => h.symbol == symbol).fold(0, (sum, h) => sum + h.quantity);
      if (heldQty < quantity) return "Insufficient quantity held";
      _balance += value;
      _updateHolding(symbol, quantity, price, false);
    }

    _orders.add(AppOrder(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
      timestamp: DateTime.now(),
    ));

    _save();
    return "Success";
  }

  void _updateHolding(String symbol, int quantity, double price, bool isBuy) {
    var idx = _holdings.indexWhere((h) => h.symbol == symbol);
    if (isBuy) {
      if (idx >= 0) {
        var h = _holdings[idx];
        double totalCost = (h.quantity * h.avgCost) + (quantity * price);
        h.quantity += quantity;
        h.avgCost = totalCost / h.quantity;
      } else {
        _holdings.add(Holding(symbol: symbol, quantity: quantity, avgCost: price));
      }
    } else {
      if (idx >= 0) {
        var h = _holdings[idx];
        h.quantity -= quantity;
        if (h.quantity == 0) {
          _holdings.removeAt(idx);
        }
      }
    }
  }

  void _save() {
    _storage.saveHoldings(_holdings);
    _storage.saveOrders(_orders);
    _storage.saveBalance(_balance);
    notifyListeners();
  }
}

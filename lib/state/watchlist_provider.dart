import 'package:flutter/foundation.dart';
import '../models/watchlist.dart';
import '../services/storage_service.dart';

class WatchlistProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Watchlist> _watchlists = [];

  WatchlistProvider(this._storage) {
    _watchlists = _storage.getWatchlists();
  }

  List<Watchlist> get watchlists => _watchlists;

  void addWatchlist(String name) {
    _watchlists.add(Watchlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      symbols: [],
    ));
    _save();
  }

  void renameWatchlist(String id, String newName) {
    var wl = _watchlists.firstWhere((w) => w.id == id);
    wl.name = newName;
    _save();
  }

  void deleteWatchlist(String id) {
    _watchlists.removeWhere((w) => w.id == id);
    if (_watchlists.isEmpty) {
      addWatchlist('My Watchlist');
    } else {
      _save();
    }
  }

  void addSymbol(String id, String symbol) {
    var wl = _watchlists.firstWhere((w) => w.id == id);
    if (!wl.symbols.contains(symbol)) {
      wl.symbols.add(symbol);
      _save();
    }
  }

  void removeSymbol(String id, String symbol) {
    var wl = _watchlists.firstWhere((w) => w.id == id);
    wl.symbols.remove(symbol);
    _save();
  }

  void reorderSymbols(String id, int oldIndex, int newIndex) {
    var wl = _watchlists.firstWhere((w) => w.id == id);
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final String item = wl.symbols.removeAt(oldIndex);
    wl.symbols.insert(newIndex, item);
    _save();
  }

  void _save() {
    _storage.saveWatchlists(_watchlists);
    notifyListeners();
  }
}

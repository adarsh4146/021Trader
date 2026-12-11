import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/stock_metadata.dart';
import '../../state/market_provider.dart';
import '../../state/watchlist_provider.dart';
import '../market/price_row.dart';
import '../theme/app_theme.dart';
import '../widgets/stock_badge.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    return Consumer<WatchlistProvider>(
      builder: (context, provider, child) {
        final watchlists = provider.watchlists;
        if (watchlists.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('No Watchlists')),
          );
        }

        if (_selectedId == null || !watchlists.any((w) => w.id == _selectedId)) {
          _selectedId = watchlists.first.id;
        }
        final selectedWatchlist = watchlists.firstWhere((w) => w.id == _selectedId);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlists'),
            actions: [
              TextButton.icon(
                onPressed: () => _showAddSymbolSheet(selectedWatchlist.id),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Stock'),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) {
                  if (action == 'new') {
                    _createNewWatchlist(provider);
                  } else if (action == 'rename') {
                    _renameWatchlist(selectedWatchlist.id, selectedWatchlist.name);
                  } else if (action == 'delete') {
                    provider.deleteWatchlist(selectedWatchlist.id);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'new',
                    child: Row(
                      children: [
                        Icon(Icons.playlist_add_rounded, size: 18),
                        SizedBox(width: 10),
                        Text('New Watchlist'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'rename',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Rename Watchlist'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.loss),
                        SizedBox(width: 10),
                        Text('Delete Watchlist', style: TextStyle(color: AppColors.loss)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: watchlists.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == watchlists.length) {
                      return GestureDetector(
                        onTap: () => _createNewWatchlist(provider),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, size: 15, color: AppColors.accent),
                              SizedBox(width: 4),
                              Text(
                                'New',
                                style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final wl = watchlists[index];
                    final isSelected = wl.id == selectedWatchlist.id;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedId = wl.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              wl.name,
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${wl.symbols.length}',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              if (selectedWatchlist.symbols.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.swipe_rounded, size: 14, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        'Drag handle to reorder · Swipe to remove',
                        style: TextStyle(
                          color: AppColors.textMuted.withValues(alpha: 0.9),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: selectedWatchlist.symbols.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryMuted,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.bookmark_add_outlined,
                                  size: 32,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '${selectedWatchlist.name} is empty',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Track your favorite NSE stocks here with real-time price updates and sparklines.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 20),
                              FilledButton.icon(
                                onPressed: () => _showAddSymbolSheet(selectedWatchlist.id),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add Stocks'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.only(top: 4, bottom: 24),
                        buildDefaultDragHandles: false,
                        itemCount: selectedWatchlist.symbols.length,
                        onReorder: (oldIndex, newIndex) {
                          provider.reorderSymbols(selectedWatchlist.id, oldIndex, newIndex);
                        },
                        itemBuilder: (context, index) {
                          final symbol = selectedWatchlist.symbols[index];
                          return Dismissible(
                            key: ValueKey('${selectedWatchlist.id}_$symbol'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                              padding: const EdgeInsets.only(right: 20),
                              alignment: Alignment.centerRight,
                              decoration: BoxDecoration(
                                color: AppColors.lossSoft,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.loss.withValues(alpha: 0.4)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.delete_outline_rounded, color: AppColors.loss, size: 20),
                                  SizedBox(width: 6),
                                  Text(
                                    'Remove',
                                    style: TextStyle(
                                      color: AppColors.loss,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) {
                              provider.removeSymbol(selectedWatchlist.id, symbol);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('$symbol removed from ${selectedWatchlist.name}'),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () {
                                      provider.addSymbol(selectedWatchlist.id, symbol);
                                    },
                                  ),
                                ),
                              );
                            },
                            child: PriceRow(
                              symbol: symbol,
                              reorderIndex: index,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _createNewWatchlist(WatchlistProvider provider) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('New Watchlist'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'e.g. Banking Picks, Long Term',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = ctrl.text.trim();
                if (name.isNotEmpty) {
                  provider.addWatchlist(name);
                  setState(() {
                    _selectedId = provider.watchlists.last.id;
                  });
                }
                Navigator.pop(dialogContext);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _renameWatchlist(String id, String currentName) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final ctrl = TextEditingController(text: currentName);
        return AlertDialog(
          title: const Text('Rename Watchlist'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Watchlist name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = ctrl.text.trim();
                if (name.isNotEmpty) {
                  context.read<WatchlistProvider>().renameWatchlist(id, name);
                }
                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddSymbolSheet(String watchlistId) {
    final feed = context.read<MarketProvider>().feed;
    final allSymbols = feed.prices.keys.toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        String searchQuery = '';
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setSheetState) {
                final wl = context
                    .watch<WatchlistProvider>()
                    .watchlists
                    .firstWhere((w) => w.id == watchlistId);

                final filtered = allSymbols.where((sym) {
                  if (searchQuery.isEmpty) return true;
                  final info = StockMetadata.get(sym);
                  return sym.toLowerCase().contains(searchQuery) ||
                      info.companyName.toLowerCase().contains(searchQuery) ||
                      info.sector.toLowerCase().contains(searchQuery);
                }).toList();

                return Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Add to ${wl.name}',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            child: const Text('Done'),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        onChanged: (v) => setSheetState(() => searchQuery = v.trim().toLowerCase()),
                        decoration: const InputDecoration(
                          hintText: 'Search stocks...',
                          prefixIcon: Icon(Icons.search_rounded, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final sym = filtered[index];
                          final info = StockMetadata.get(sym);
                          final isAdded = wl.symbols.contains(sym);
                          final price = feed.prices[sym]!.value;

                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            leading: StockAvatar(symbol: sym, size: 38),
                            title: Text(
                              sym,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${info.companyName} · ${formatCurrency(price)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            trailing: Icon(
                              isAdded
                                  ? Icons.check_circle_rounded
                                  : Icons.add_circle_outline_rounded,
                              color: isAdded ? AppColors.gain : AppColors.textMuted,
                            ),
                            onTap: () {
                              final wlProvider = context.read<WatchlistProvider>();
                              if (isAdded) {
                                wlProvider.removeSymbol(watchlistId, sym);
                              } else {
                                wlProvider.addSymbol(watchlistId, sym);
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

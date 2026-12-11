import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/stock_metadata.dart';
import '../../state/market_provider.dart';
import '../theme/app_theme.dart';
import 'price_row.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Gainers',
    'Losers',
    'Banking',
    'IT',
    'Energy',
    'FMCG',
    'Telecom',
    'Infra',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketProvider>().feed;
    final allSymbols = feed.prices.keys.toList();
    final allNotifiers = feed.prices.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('Markets'),
            SizedBox(width: 10),
            _LiveBadge(),
          ],
        ),
      ),
      body: Column(
        children: [
          AnimatedBuilder(
            animation: Listenable.merge(allNotifiers),
            builder: (context, child) {
              int gainers = 0;
              int losers = 0;
              double sumChangePct = 0;

              for (final sym in allSymbols) {
                final ltp = feed.prices[sym]!.value;
                final prev = feed.prevCloses[sym]!;
                final pct = ((ltp - prev) / prev) * 100;
                sumChangePct += pct;
                if (ltp >= prev) {
                  gainers++;
                } else {
                  losers++;
                }
              }

              final avgPct = allSymbols.isNotEmpty ? sumChangePct / allSymbols.length : 0.0;
              final isUp = avgPct >= 0;

              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF162033), Color(0xFF111827)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NSE WATCH · 10 EQUITIES',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Market Breadth',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isUp ? AppColors.gainSoft : AppColors.lossSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Avg ${isUp ? '+' : ''}${avgPct.toStringAsFixed(2)}%',
                              style: AppTheme.tabularNumber.copyWith(
                                color: isUp ? AppColors.gain : AppColors.loss,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: SizedBox(
                          height: 6,
                          child: Row(
                            children: [
                              if (gainers > 0)
                                Expanded(
                                  flex: gainers,
                                  child: Container(color: AppColors.gain),
                                ),
                              if (gainers > 0 && losers > 0)
                                const SizedBox(width: 2),
                              if (losers > 0)
                                Expanded(
                                  flex: losers,
                                  child: Container(color: AppColors.loss),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$gainers Advancing',
                            style: const TextStyle(
                              color: AppColors.gain,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$losers Declining',
                            style: const TextStyle(
                              color: AppColors.loss,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _query = val.trim().toLowerCase()),
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search symbol, company, or sector...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedBuilder(
              animation: Listenable.merge(
                (_selectedFilter == 'Gainers' || _selectedFilter == 'Losers')
                    ? allNotifiers
                    : const [],
              ),
              builder: (context, child) {
                final filtered = allSymbols.where((sym) {
                  final info = StockMetadata.get(sym);
                  if (_query.isNotEmpty) {
                    final matchesQuery = sym.toLowerCase().contains(_query) ||
                        info.companyName.toLowerCase().contains(_query) ||
                        info.sector.toLowerCase().contains(_query);
                    if (!matchesQuery) return false;
                  }
                  if (_selectedFilter == 'All') return true;
                  if (_selectedFilter == 'Gainers') {
                    return feed.prices[sym]!.value >= feed.prevCloses[sym]!;
                  }
                  if (_selectedFilter == 'Losers') {
                    return feed.prices[sym]!.value < feed.prevCloses[sym]!;
                  }
                  return info.sector == _selectedFilter;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off_rounded, size: 42, color: AppColors.textMuted),
                        const SizedBox(height: 10),
                        const Text(
                          'No matching stocks',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Try clearing your search or changing the filter.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {
                              _query = '';
                              _selectedFilter = 'All';
                            });
                          },
                          child: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 2, bottom: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final symbol = filtered[index];
                    return PriceRow(key: ValueKey('mkt_$symbol'), symbol: symbol);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.gainSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gain.withValues(alpha: 0.4)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: AppColors.gain),
          SizedBox(width: 5),
          Text(
            'LIVE',
            style: TextStyle(
              color: AppColors.gain,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

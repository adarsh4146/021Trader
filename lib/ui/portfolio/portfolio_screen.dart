import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/portfolio_provider.dart';
import '../theme/app_theme.dart';
import 'portfolio_components.dart';

enum _PortfolioTab { holdings, orders }

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  SortOption _sortOption = SortOption.pnl;
  _PortfolioTab _activeTab = _PortfolioTab.holdings;

  @override
  Widget build(BuildContext context) {
    return Consumer<PortfolioProvider>(
      builder: (context, portfolio, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Portfolio'),
          ),
          body: Column(
            children: [
              PortfolioSummary(portfolio: portfolio),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SegmentButton(
                                label: 'Holdings (${portfolio.holdings.length})',
                                selected: _activeTab == _PortfolioTab.holdings,
                                onTap: () => setState(() => _activeTab = _PortfolioTab.holdings),
                              ),
                            ),
                            Expanded(
                              child: _SegmentButton(
                                label: 'Orders (${portfolio.orders.length})',
                                selected: _activeTab == _PortfolioTab.orders,
                                onTap: () => setState(() => _activeTab = _PortfolioTab.orders),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_activeTab == _PortfolioTab.holdings) ...[
                      const SizedBox(width: 10),
                      PopupMenuButton<SortOption>(
                        initialValue: _sortOption,
                        onSelected: (val) => setState(() => _sortOption = val),
                        tooltip: 'Sort holdings',
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.sort_rounded, size: 17, color: AppColors.textSecondary),
                              const SizedBox(width: 5),
                              Text(
                                _sortLabel(_sortOption),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: SortOption.pnl, child: Text('Sort by P&L')),
                          PopupMenuItem(value: SortOption.value, child: Text('Sort by Value')),
                          PopupMenuItem(value: SortOption.symbol, child: Text('Sort by Symbol')),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _activeTab == _PortfolioTab.holdings
                    ? (portfolio.holdings.isEmpty
                        ? const _EmptyPortfolioState(
                            icon: Icons.pie_chart_outline_rounded,
                            title: 'No holdings yet',
                            subtitle: 'Place a buy order from Markets or Watchlist to build your portfolio.',
                          )
                        : HoldingsList(portfolio: portfolio, sortOption: _sortOption))
                    : (portfolio.orders.isEmpty
                        ? const _EmptyPortfolioState(
                            icon: Icons.receipt_long_outlined,
                            title: 'No executed orders',
                            subtitle: 'Your completed buy and sell transactions will appear here.',
                          )
                        : OrdersList(orders: portfolio.orders)),
              ),
            ],
          ),
        );
      },
    );
  }

  String _sortLabel(SortOption opt) {
    switch (opt) {
      case SortOption.pnl:
        return 'P&L';
      case SortOption.value:
        return 'Value';
      case SortOption.symbol:
        return 'A–Z';
    }
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryMuted : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.textSecondary,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _EmptyPortfolioState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyPortfolioState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, size: 30, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../models/stock_metadata.dart';
import '../../state/market_provider.dart';
import '../../state/portfolio_provider.dart';
import '../theme/app_theme.dart';
import '../trade/trade_ticket.dart';
import '../widgets/stock_badge.dart';
import 'package:provider/provider.dart';

enum SortOption { pnl, symbol, value }

class PortfolioSummary extends StatelessWidget {
  final PortfolioProvider portfolio;
  const PortfolioSummary({super.key, required this.portfolio});

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketProvider>().feed;
    final notifiers = portfolio.holdings.map((h) => feed.prices[h.symbol]!).toList();

    return AnimatedBuilder(
      animation: Listenable.merge(notifiers),
      builder: (context, child) {
        double totalInvested = 0;
        double currentValue = 0;

        for (final h in portfolio.holdings) {
          totalInvested += h.quantity * h.avgCost;
          final ltp = feed.prices[h.symbol]!.value;
          currentValue += h.quantity * ltp;
        }

        final totalPnl = currentValue - totalInvested;
        final totalPnlPct = totalInvested > 0 ? (totalPnl / totalInvested) * 100 : 0.0;
        final totalNetWorth = currentValue + portfolio.balance;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF182238), Color(0xFF101726)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL NET WORTH',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 13,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Cash ${formatCurrency(portfolio.balance)}',
                            style: AppTheme.tabularNumber.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        formatCurrency(totalNetWorth),
                        style: AppTheme.tabularNumber.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                    if (portfolio.holdings.isNotEmpty)
                      ChangePill(
                        change: totalPnl,
                        changePct: totalPnlPct,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricColumn(
                          label: 'Invested',
                          value: formatCurrency(totalInvested),
                        ),
                      ),
                      Container(width: 1, height: 30, color: AppColors.border),
                      Expanded(
                        child: _MetricColumn(
                          label: 'Current',
                          value: formatCurrency(currentValue),
                          alignEnd: false,
                        ),
                      ),
                      Container(width: 1, height: 30, color: AppColors.border),
                      Expanded(
                        child: _MetricColumn(
                          label: 'Total P&L',
                          value: formatCurrency(totalPnl, showSign: true),
                          valueColor: portfolio.holdings.isEmpty
                              ? AppColors.textSecondary
                              : (totalPnl >= 0 ? AppColors.gain : AppColors.loss),
                          alignEnd: true,
                        ),
                      ),
                    ],
                  ),
                ),
                if (portfolio.holdings.isNotEmpty && totalNetWorth > 0) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 6,
                      child: Row(
                        children: [
                          ...portfolio.holdings.map((h) {
                            final val = h.quantity * feed.prices[h.symbol]!.value;
                            final flex = ((val / totalNetWorth) * 1000).round().clamp(1, 1000);
                            final color = StockMetadata.get(h.symbol).badgeColor;
                            return Expanded(
                              flex: flex,
                              child: Container(
                                margin: const EdgeInsets.only(right: 1.5),
                                color: color,
                              ),
                            );
                          }),
                          if (portfolio.balance > 0)
                            Expanded(
                              flex: ((portfolio.balance / totalNetWorth) * 1000)
                                  .round()
                                  .clamp(1, 1000),
                              child: Container(color: AppColors.surfaceHighlight),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool alignEnd;

  const _MetricColumn({
    required this.label,
    required this.value,
    this.valueColor,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(
              value,
              style: AppTheme.tabularNumber.copyWith(
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HoldingsList extends StatelessWidget {
  final PortfolioProvider portfolio;
  final SortOption sortOption;

  const HoldingsList({
    super.key,
    required this.portfolio,
    required this.sortOption,
  });

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketProvider>().feed;
    final notifiers = portfolio.holdings.map((h) => feed.prices[h.symbol]!).toList();

    return AnimatedBuilder(
      animation: Listenable.merge(notifiers),
      builder: (context, child) {
        final sorted = List.of(portfolio.holdings);
        sorted.sort((a, b) {
          final ltpA = feed.prices[a.symbol]!.value;
          final ltpB = feed.prices[b.symbol]!.value;

          if (sortOption == SortOption.pnl) {
            final pnlA = (ltpA - a.avgCost) * a.quantity;
            final pnlB = (ltpB - b.avgCost) * b.quantity;
            return pnlB.compareTo(pnlA);
          } else if (sortOption == SortOption.value) {
            final valA = ltpA * a.quantity;
            final valB = ltpB * b.quantity;
            return valB.compareTo(valA);
          } else {
            return a.symbol.compareTo(b.symbol);
          }
        });

        return ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 20),
          itemCount: sorted.length,
          itemBuilder: (context, index) {
            final h = sorted[index];
            final ltp = feed.prices[h.symbol]!.value;
            final pnl = (ltp - h.avgCost) * h.quantity;
            final pnlPct = ((ltp - h.avgCost) / h.avgCost) * 100;
            final val = ltp * h.quantity;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TradeTicket(symbol: h.symbol),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        StockAvatar(symbol: h.symbol, size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                h.symbol,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${h.quantity} Qty · Avg ${formatCurrency(h.avgCost)}',
                                style: AppTheme.tabularNumber.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'LTP ${formatCurrency(ltp)}',
                                style: AppTheme.tabularNumber.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formatCurrency(val),
                              style: AppTheme.tabularNumber.copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            ChangePill(
                              change: pnl,
                              changePct: pnlPct,
                              compact: false,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class OrdersList extends StatelessWidget {
  final List<AppOrder> orders;
  const OrdersList({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final reversed = orders.reversed.toList();
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      itemCount: reversed.length,
      itemBuilder: (context, index) {
        final order = reversed[index];
        final isBuy = order.side == OrderSide.buy;
        final sideColor = isBuy ? AppColors.gain : AppColors.loss;
        final sideBg = isBuy ? AppColors.gainSoft : AppColors.lossSoft;
        final total = order.quantity * order.price;
        final timeStr = _formatTimestamp(order.timestamp);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                StockAvatar(symbol: order.symbol, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            order.symbol,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: sideBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isBuy ? 'BUY' : 'SELL',
                              style: TextStyle(
                                color: sideColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.quantity} shares @ ${formatCurrency(order.price)}',
                        style: AppTheme.tabularNumber.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatCurrency(total),
                      style: AppTheme.tabularNumber.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeStr,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTimestamp(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} · $h:$m';
  }
}

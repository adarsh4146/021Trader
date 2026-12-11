import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../models/stock_metadata.dart';
import '../../state/market_provider.dart';
import '../../state/portfolio_provider.dart';
import '../../state/watchlist_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/sparkline_chart.dart';
import '../widgets/stock_badge.dart';

class TradeTicket extends StatefulWidget {
  final String symbol;
  const TradeTicket({super.key, required this.symbol});

  @override
  State<TradeTicket> createState() => _TradeTicketState();
}

class _TradeTicketState extends State<TradeTicket> {
  OrderSide _side = OrderSide.buy;
  final TextEditingController _qtyCtrl = TextEditingController(text: '1');
  String? _error;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  int get _qty => int.tryParse(_qtyCtrl.text) ?? 0;

  void _setQty(int value) {
    final clamped = value < 0 ? 0 : value;
    _qtyCtrl.text = clamped.toString();
    _qtyCtrl.selection = TextSelection.fromPosition(
      TextPosition(offset: _qtyCtrl.text.length),
    );
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketProvider>().feed;
    final portfolio = context.watch<PortfolioProvider>();
    final watchlistProvider = context.watch<WatchlistProvider>();
    final priceNotifier = feed.prices[widget.symbol]!;
    final prevClose = feed.prevCloses[widget.symbol]!;
    final history = feed.priceHistory[widget.symbol] ?? [prevClose, priceNotifier.value];
    final info = StockMetadata.get(widget.symbol);

    final heldQty = portfolio.holdings
        .where((h) => h.symbol == widget.symbol)
        .fold(0, (sum, h) => sum + h.quantity);

    final primaryWatchlist = watchlistProvider.watchlists.isNotEmpty
        ? watchlistProvider.watchlists.first
        : null;
    final isWatchlisted =
        primaryWatchlist != null && primaryWatchlist.symbols.contains(widget.symbol);

    final isBuy = _side == OrderSide.buy;
    final actionColor = isBuy ? AppColors.gain : AppColors.loss;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            StockAvatar(symbol: widget.symbol, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.symbol,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          info.sector,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    info.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (primaryWatchlist != null)
            IconButton(
              tooltip: isWatchlisted ? 'Remove from watchlist' : 'Add to watchlist',
              icon: Icon(
                isWatchlisted ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: isWatchlisted ? AppColors.primary : AppColors.textSecondary,
              ),
              onPressed: () {
                if (isWatchlisted) {
                  watchlistProvider.removeSymbol(primaryWatchlist.id, widget.symbol);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Removed ${widget.symbol} from ${primaryWatchlist.name}')),
                  );
                } else {
                  watchlistProvider.addSymbol(primaryWatchlist.id, widget.symbol);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added ${widget.symbol} to ${primaryWatchlist.name}')),
                  );
                }
              },
            ),
        ],
      ),
      body: ValueListenableBuilder<double>(
        valueListenable: priceNotifier,
        builder: (context, price, child) {
          final change = price - prevClose;
          final changePct = (change / prevClose) * 100;
          final trendColor = change >= 0 ? AppColors.gain : AppColors.loss;
          final qty = _qty;
          final projected = qty * price;
          final maxBuyQty = price > 0 ? (portfolio.balance / price).floor() : 0;
          final maxForSide = isBuy ? maxBuyQty : heldQty;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'MARKET PRICE',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatCurrency(price),
                                      style: AppTheme.tabularNumber.copyWith(
                                        color: AppColors.textPrimary,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.6,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    ChangePill(change: change, changePct: changePct),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Prev Close ${formatCurrency(prevClose)}',
                                      style: AppTheme.tabularNumber.copyWith(
                                        color: AppColors.textMuted,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 120,
                              width: double.infinity,
                              child: SparklineChart(
                                points: history,
                                color: trendColor,
                                strokeWidth: 2.2,
                                showGradientFill: true,
                                referenceLine: prevClose,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SideToggleButton(
                                label: 'BUY',
                                selected: isBuy,
                                activeColor: AppColors.gain,
                                onTap: () => setState(() {
                                  _side = OrderSide.buy;
                                  _error = null;
                                }),
                              ),
                            ),
                            Expanded(
                              child: _SideToggleButton(
                                label: 'SELL',
                                selected: !isBuy,
                                activeColor: AppColors.loss,
                                onTap: () => setState(() {
                                  _side = OrderSide.sell;
                                  _error = null;
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Quantity',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  isBuy
                                      ? 'Cash: ${formatCurrency(portfolio.balance)}'
                                      : 'Held: $heldQty shares',
                                  style: AppTheme.tabularNumber.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _StepperButton(
                                  icon: Icons.remove_rounded,
                                  onTap: () => _setQty((qty - 1).clamp(1, 999999)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _qtyCtrl,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                    style: AppTheme.tabularNumber.copyWith(
                                      color: AppColors.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: '0',
                                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    onChanged: (_) => setState(() => _error = null),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                _StepperButton(
                                  icon: Icons.add_rounded,
                                  onTap: () => _setQty(qty + 1),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final preset in const [1, 5, 10, 25])
                                  _QuickQtyChip(
                                    label: '$preset',
                                    selected: qty == preset,
                                    onTap: () => _setQty(preset),
                                  ),
                                _QuickQtyChip(
                                  label: 'Max ($maxForSide)',
                                  selected: maxForSide > 0 && qty == maxForSide,
                                  onTap: maxForSide > 0 ? () => _setQty(maxForSide) : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.lossSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.loss.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: AppColors.loss, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: AppColors.loss,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            _SummaryRow(
                              label: 'Order Type',
                              value: 'Market · Instant',
                            ),
                            const SizedBox(height: 10),
                            _SummaryRow(
                              label: 'Shares × Price',
                              value: '$qty × ${formatCurrency(price)}',
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Estimated Total',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  formatCurrency(projected),
                                  style: AppTheme.tabularNumber.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  12 + MediaQuery.of(context).padding.bottom,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: actionColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      if (qty <= 0) {
                        setState(() => _error = 'Enter a valid quantity');
                        return;
                      }
                      final res = portfolio.placeOrder(widget.symbol, _side, qty, price);
                      if (res == 'Success') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${isBuy ? 'Bought' : 'Sold'} $qty ${widget.symbol} @ ${formatCurrency(price)}',
                            ),
                          ),
                        );
                        Navigator.pop(context);
                      } else {
                        setState(() => _error = res);
                      }
                    },
                    child: Text(
                      '${isBuy ? 'Buy' : 'Sell'} ${widget.symbol} · ${formatCurrency(projected)}',
                      style: AppTheme.tabularNumber,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SideToggleButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _SideToggleButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? activeColor.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? activeColor.withValues(alpha: 0.6) : Colors.transparent,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeColor : AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 20),
        ),
      ),
    );
  }
}

class _QuickQtyChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _QuickQtyChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryMuted : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.tabularNumber.copyWith(
            color: onTap == null
                ? AppColors.textMuted
                : (selected ? AppColors.primary : AppColors.textSecondary),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
        ),
        Text(
          value,
          style: AppTheme.tabularNumber.copyWith(
            color: AppColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

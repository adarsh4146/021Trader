import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/stock_metadata.dart';
import '../../state/market_provider.dart';
import '../theme/app_theme.dart';
import '../trade/trade_ticket.dart';
import '../widgets/sparkline_chart.dart';
import '../widgets/stock_badge.dart';

class PriceRow extends StatefulWidget {
  final String symbol;
  final int? reorderIndex;

  const PriceRow({
    super.key,
    required this.symbol,
    this.reorderIndex,
  });

  @override
  State<PriceRow> createState() => _PriceRowState();
}

class _PriceRowState extends State<PriceRow> with SingleTickerProviderStateMixin {
  late ValueNotifier<double> _priceNotifier;
  late double _prevClose;
  late List<double> _history;
  late AnimationController _animController;
  late Animation<Color?> _flashAnim;
  double? _lastPrice;

  @override
  void initState() {
    super.initState();
    final feed = context.read<MarketProvider>().feed;
    _priceNotifier = feed.prices[widget.symbol]!;
    _prevClose = feed.prevCloses[widget.symbol]!;
    _history = feed.priceHistory[widget.symbol] ?? [_prevClose, _priceNotifier.value];
    _lastPrice = _priceNotifier.value;

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _flashAnim = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _priceNotifier.addListener(_onPriceUpdate);
  }

  @override
  void dispose() {
    _priceNotifier.removeListener(_onPriceUpdate);
    _animController.dispose();
    super.dispose();
  }

  void _onPriceUpdate() {
    if (!mounted) return;
    final newPrice = _priceNotifier.value;
    if (_lastPrice != null && newPrice != _lastPrice) {
      final flashColor = newPrice > _lastPrice!
          ? AppColors.gain.withValues(alpha: 0.16)
          : AppColors.loss.withValues(alpha: 0.16);
      _flashAnim = ColorTween(
        begin: flashColor,
        end: Colors.transparent,
      ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
      _animController.forward(from: 0);
    }
    _lastPrice = newPrice;
  }

  @override
  Widget build(BuildContext context) {
    final info = StockMetadata.get(widget.symbol);

    return ValueListenableBuilder<double>(
      valueListenable: _priceNotifier,
      builder: (context, price, child) {
        final change = price - _prevClose;
        final changePct = (change / _prevClose) * 100;
        final trendColor = change >= 0 ? AppColors.gain : AppColors.loss;

        return AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              child: Material(
                color: Color.alphaBlend(
                  _flashAnim.value ?? Colors.transparent,
                  AppColors.surface,
                ),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TradeTicket(symbol: widget.symbol),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        if (widget.reorderIndex != null) ...[
                          ReorderableDragStartListener(
                            index: widget.reorderIndex!,
                            child: const Padding(
                              padding: EdgeInsets.only(right: 10),
                              child: Icon(
                                Icons.drag_indicator_rounded,
                                color: AppColors.textMuted,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                        StockAvatar(symbol: widget.symbol, size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      widget.symbol,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                              const SizedBox(height: 3),
                              Text(
                                info.companyName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 56,
                          height: 28,
                          child: SparklineChart(
                            points: _history,
                            color: trendColor,
                            strokeWidth: 1.7,
                            referenceLine: _prevClose,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formatCurrency(price),
                              style: AppTheme.tabularNumber.copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ChangePill(
                              change: change,
                              changePct: changePct,
                              compact: true,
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

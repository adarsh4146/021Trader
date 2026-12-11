import 'package:flutter/material.dart';
import '../../models/stock_metadata.dart';
import '../theme/app_theme.dart';

class StockAvatar extends StatelessWidget {
  final String symbol;
  final double size;

  const StockAvatar({
    super.key,
    required this.symbol,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final info = StockMetadata.get(symbol);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: info.badgeColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: info.badgeColor.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        info.shortInitials,
        style: TextStyle(
          color: info.badgeColor,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class ChangePill extends StatelessWidget {
  final double change;
  final double changePct;
  final bool compact;

  const ChangePill({
    super.key,
    required this.change,
    required this.changePct,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = change >= 0;
    final fg = isPositive ? AppColors.gain : AppColors.loss;
    final bg = isPositive ? AppColors.gainSoft : AppColors.lossSoft;
    final arrow = isPositive ? '▲' : '▼';
    final sign = isPositive ? '+' : '';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        compact
            ? '$arrow $sign${changePct.toStringAsFixed(2)}%'
            : '$arrow $sign${change.toStringAsFixed(2)} ($sign${changePct.toStringAsFixed(2)}%)',
        style: AppTheme.tabularNumber.copyWith(
          color: fg,
          fontSize: compact ? 11.5 : 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

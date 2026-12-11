enum OrderSide { buy, sell }

class AppOrder {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final double price;
  final DateTime timestamp;

  AppOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.timestamp,
  });

  factory AppOrder.fromJson(Map<String, dynamic> json) {
    return AppOrder(
      id: json['id'],
      symbol: json['symbol'],
      side: json['side'] == 'buy' ? OrderSide.buy : OrderSide.sell,
      quantity: json['quantity'],
      price: json['price'].toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'side': side == OrderSide.buy ? 'buy' : 'sell',
      'quantity': quantity,
      'price': price,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

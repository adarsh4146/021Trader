class Holding {
  final String symbol;
  int quantity;
  double avgCost;

  Holding({required this.symbol, required this.quantity, required this.avgCost});

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'],
      quantity: json['quantity'],
      avgCost: json['avgCost'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'avgCost': avgCost,
    };
  }
}

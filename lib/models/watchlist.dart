class Watchlist {
  final String id;
  String name;
  List<String> symbols;

  Watchlist({required this.id, required this.name, required this.symbols});

  factory Watchlist.fromJson(Map<String, dynamic> json) {
    return Watchlist(
      id: json['id'],
      name: json['name'],
      symbols: List<String>.from(json['symbols']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'symbols': symbols,
    };
  }
}

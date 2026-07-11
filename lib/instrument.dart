class Instrument {
  final int? id;               // null until SQLite assigns it
  final String name;
  final String type;
  final double price;

  const Instrument({
    this.id,
    required this.name,
    required this.type,
    required this.price,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'price': price,
      };

  factory Instrument.fromMap(Map<String, dynamic> m) => Instrument(
        id: m['id'] as int?,
        name: m['name'] as String,
        type: m['type'] as String,
        price: m['price'] as double,
      );
}

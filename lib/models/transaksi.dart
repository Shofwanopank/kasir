class Transaksi {
  final int? id;
  final DateTime tanggal;
  final int total;
  final int bayar;
  final int kembali;
  final String items;

  Transaksi({
    this.id,
    required this.tanggal,
    required this.total,
    required this.bayar,
    required this.kembali,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'total': total,
      'bayar': bayar,
      'kembali': kembali,
      'items': items,
    };
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'],
      tanggal: DateTime.parse(map['tanggal']),
      total: map['total'],
      bayar: map['bayar'],
      kembali: map['kembali'],
      items: map['items'],
    );
  }
}
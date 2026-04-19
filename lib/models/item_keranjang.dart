import 'roti.dart';

class ItemKeranjang {
  Roti roti;
  int jumlah;

  ItemKeranjang({
    required this.roti,
    this.jumlah = 1,
  });

  int get subtotal => roti.harga * jumlah;

  Map<String, dynamic> toMap() {
    return {
      'roti_id': roti.id,
      'nama': roti.nama,
      'harga': roti.harga,
      'jumlah': jumlah,
    };
  }
}
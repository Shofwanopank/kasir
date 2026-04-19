class Roti {
  final int id;
  final String nama;
  final int harga;
  final String imageAsset;

  Roti({
    required this.id,
    required this.nama,
    required this.harga,
    this.imageAsset = 'assets/roti.png',
  });

  static List<Roti> getDaftarRoti() {
    return [
      Roti(id: 1, nama: 'Roti Coklat', harga: 5000),
      Roti(id: 2, nama: 'Roti Keju', harga: 6000),
      Roti(id: 3, nama: 'Roti Sosis', harga: 7000),
      Roti(id: 4, nama: 'Roti Pisang', harga: 5500),
      Roti(id: 5, nama: 'Roti Kacang', harga: 5000),
    ];
  }
}
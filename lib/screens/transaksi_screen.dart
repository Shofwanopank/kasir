import 'package:flutter/material.dart';
import '../models/roti.dart';
import '../models/item_keranjang.dart';
import 'keranjang_screen.dart';

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  final List<ItemKeranjang> _keranjang = [];

  // Format Rupiah manual
  String _formatRupiah(int angka) {
    String str = angka.toString();
    String hasil = '';
    int count = 0;
    
    for (int i = str.length - 1; i >= 0; i--) {
      hasil = str[i] + hasil;
      count++;
      if (count % 3 == 0 && i != 0) {
        hasil = '.' + hasil;
      }
    }
    return 'Rp $hasil';
  }

  // Hitung total semua pesanan
  int get _totalSemuaPesanan {
    int total = 0;
    for (var item in _keranjang) {
      total += item.subtotal;
    }
    return total;
  }

  // Tambah jumlah produk
  void _tambahJumlah(Roti roti) {
    setState(() {
      var existingItem = _keranjang.firstWhere(
        (item) => item.roti.id == roti.id,
        orElse: () => ItemKeranjang(roti: roti, jumlah: 0),
      );
      
      if (_keranjang.contains(existingItem)) {
        existingItem.jumlah++;
      } else {
        _keranjang.add(ItemKeranjang(roti: roti));
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${roti.nama} +1'),
        duration: const Duration(milliseconds: 500),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Kurang jumlah produk
  void _kurangJumlah(Roti roti) {
    setState(() {
      var existingItem = _keranjang.firstWhere(
        (item) => item.roti.id == roti.id,
        orElse: () => ItemKeranjang(roti: roti, jumlah: 0),
      );
      
      if (_keranjang.contains(existingItem)) {
        if (existingItem.jumlah > 1) {
          existingItem.jumlah--;
        } else {
          _keranjang.remove(existingItem);
        }
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${roti.nama} -1'),
        duration: const Duration(milliseconds: 500),
        backgroundColor: Colors.red,
      ),
    );
  }

  // Hapus item dari keranjang
  void _hapusItem(ItemKeranjang item) {
    setState(() {
      _keranjang.remove(item);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.roti.nama} dihapus'),
        duration: const Duration(milliseconds: 500),
        backgroundColor: Colors.orange,
      ),
    );
  }

  // Kosongkan semua keranjang
  void _kosongkanKeranjang() {
    if (_keranjang.isEmpty) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kosongkan Keranjang?'),
        content: const Text('Semua pesanan akan dihapus. Yakin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _keranjang.clear();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Keranjang dikosongkan')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesan Roti'),
        backgroundColor: const Color(0xFF8B4513),
        foregroundColor: Colors.white,
        actions: [
          // Tombol keranjang dengan badge jumlah item
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  if (_keranjang.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KeranjangScreen(keranjang: _keranjang),
                      ),
                    ).then((_) => setState(() {}));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Keranjang masih kosong')),
                    );
                  }
                },
              ),
              if (_keranjang.isNotEmpty)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '${_keranjang.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // LIST PRODUK
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: Roti.getDaftarRoti().length,
              itemBuilder: (context, index) {
                final roti = Roti.getDaftarRoti()[index];
                
                // Cek jumlah item di keranjang
                int jumlahDiKeranjang = 0;
                for (var item in _keranjang) {
                  if (item.roti.id == roti.id) {
                    jumlahDiKeranjang = item.jumlah;
                    break;
                  }
                }
                
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon produk
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.brown[100],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bakery_dining,
                          size: 48,
                          color: Color(0xFF8B4513),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Nama produk
                      Text(
                        roti.nama,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Harga
                      Text(
                        _formatRupiah(roti.harga),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Tombol + dan - dengan jumlah
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Tombol MINUS
                          InkWell(
                            onTap: jumlahDiKeranjang > 0 
                                ? () => _kurangJumlah(roti) 
                                : null,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: jumlahDiKeranjang > 0 
                                    ? Colors.red.shade100 
                                    : Colors.grey.shade200,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.remove,
                                size: 20,
                                color: jumlahDiKeranjang > 0 
                                    ? Colors.red 
                                    : Colors.grey,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Jumlah
                          Container(
                            width: 40,
                            alignment: Alignment.center,
                            child: Text(
                              '$jumlahDiKeranjang',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Tombol PLUS
                          InkWell(
                            onTap: () => _tambahJumlah(roti),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add,
                                size: 20,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          // BOTTOM BAR - TOTAL PESANAN
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Ringkasan pesanan (jika ada item)
                if (_keranjang.isNotEmpty)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _keranjang.length,
                      itemBuilder: (context, index) {
                        final item = _keranjang[index];
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.bakery_dining, size: 20),
                          title: Text(
                            item.roti.nama,
                            style: const TextStyle(fontSize: 14),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${item.jumlah} x ${_formatRupiah(item.roti.harga)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18),
                                onPressed: () => _hapusItem(item),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                color: Colors.red,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                
                // Divider
                if (_keranjang.isNotEmpty)
                  const Divider(height: 1),
                
                // Total dan tombol
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TOTAL PESANAN',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            _formatRupiah(_totalSemuaPesanan),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8B4513),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Tombol kosongkan keranjang
                          if (_keranjang.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.delete_sweep),
                              onPressed: _kosongkanKeranjang,
                              color: Colors.red,
                              tooltip: 'Kosongkan Keranjang',
                            ),
                          const SizedBox(width: 8),
                          // Tombol lanjut ke pembayaran
                          ElevatedButton.icon(
                            onPressed: _keranjang.isEmpty 
                                ? null 
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => KeranjangScreen(keranjang: _keranjang),
                                      ),
                                    ).then((_) => setState(() {}));
                                  },
                            icon: const Icon(Icons.payment),
                            label: const Text('LANJUT BAYAR'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B4513),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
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
        ],
      ),
    );
  }
}
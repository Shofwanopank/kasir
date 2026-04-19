import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item_keranjang.dart';
import '../database/database_helper.dart';
import '../models/transaksi.dart';

class KeranjangScreen extends StatefulWidget {
  final List<ItemKeranjang> keranjang;
  
  const KeranjangScreen({super.key, required this.keranjang});

  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  final TextEditingController _bayarController = TextEditingController();
  String _kembali = '0';
  String _errorMessage = '';

  int get totalHarga {
    return widget.keranjang.fold(0, (sum, item) => sum + item.subtotal);
  }

  void _hitungKembali() {
    final bayar = int.tryParse(_bayarController.text);
    if (bayar != null && bayar >= totalHarga) {
      setState(() {
        _kembali = (bayar - totalHarga).toString();
        _errorMessage = '';
      });
    } else if (bayar != null && bayar < totalHarga) {
      setState(() {
        _errorMessage = 'Uang tidak cukup!';
        _kembali = '0';
      });
    }
  }

  Future<void> _prosesBayar() async {
    final bayar = int.tryParse(_bayarController.text);
    
    if (bayar == null || bayar < totalHarga) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah pembayaran tidak valid!')),
      );
      return;
    }
    
    final kembali = bayar - totalHarga;
    final itemsJson = widget.keranjang.map((item) => 
      '${item.roti.nama} x${item.jumlah} = Rp${item.subtotal}'
    ).join('\n');
    
    final transaksi = Transaksi(
      tanggal: DateTime.now(),
      total: totalHarga,
      bayar: bayar,
      kembali: kembali,
      items: itemsJson,
    );
    
    await DatabaseHelper().insertTransaksi(transaksi);
    
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Icon(Icons.check_circle, color: Colors.green, size: 64),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Pembayaran Berhasil!', 
                style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text('Total: Rp ${NumberFormat('#,###').format(totalHarga)}'),
              Text('Bayar: Rp ${NumberFormat('#,###').format(bayar)}'),
              Text('Kembali: Rp ${NumberFormat('#,###').format(kembali)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, true);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang & Bayar'),
        backgroundColor: const Color(0xFF8B4513),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.keranjang.length,
              itemBuilder: (context, index) {
                final item = widget.keranjang[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.bakery_dining),
                    title: Text(item.roti.nama),
                    subtitle: Text('${item.jumlah} x Rp ${item.roti.harga}'),
                    trailing: Text(
                      'Rp ${NumberFormat('#,###').format(item.subtotal)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL', style: TextStyle(fontSize: 20)),
                    Text(
                      'Rp ${NumberFormat('#,###').format(totalHarga)}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _bayarController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'BAYAR',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    errorText: _errorMessage.isNotEmpty ? _errorMessage : null,
                  ),
                  onChanged: (_) => _hitungKembali(),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('KEMBALI', style: TextStyle(fontSize: 16)),
                    Text(
                      'Rp ${NumberFormat('#,###').format(int.tryParse(_kembali) ?? 0)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _prosesBayar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('BAYAR', style: TextStyle(fontSize: 16)),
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
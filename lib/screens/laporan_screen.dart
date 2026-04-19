import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/transaksi.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  DateTime _selectedDate = DateTime.now();
  List<Transaksi> _transaksi = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLaporan();
  }

  Future<void> _loadLaporan() async {
    setState(() {
      _isLoading = true;
    });
    
    final data = await DatabaseHelper().getTransaksiByDate(_selectedDate);
    
    setState(() {
      _transaksi = data;
      _isLoading = false;
    });
  }

  int get _totalPenjualan {
    int total = 0;
    for (var t in _transaksi) {
      total += t.total;
    }
    return total;
  }

  int get _totalTransaksi => _transaksi.length;

  Map<String, int> get _produkTerlaris {
    Map<String, int> penjualan = {};
    
    for (var t in _transaksi) {
      List<String> lines = t.items.split('\n');
      for (var line in lines) {
        if (line.isNotEmpty) {
          // Cari pola "Nama Roti xJumlah"
          RegExpMatch? match = RegExp(r'(.+?) x(\d+)').firstMatch(line);
          if (match != null) {
            String nama = match.group(1)!.trim();
            int jumlah = int.parse(match.group(2)!);
            penjualan[nama] = (penjualan[nama] ?? 0) + jumlah;
          }
        }
      }
    }
    return penjualan;
  }

  String get _namaTerlaris {
    if (_produkTerlaris.isEmpty) return '-';
    
    String terlaris = '';
    int maxJumlah = 0;
    
    _produkTerlaris.forEach((nama, jumlah) {
      if (jumlah > maxJumlah) {
        maxJumlah = jumlah;
        terlaris = nama;
      }
    });
    return terlaris;
  }

  int get _jumlahTerlaris {
    if (_produkTerlaris.isEmpty) return 0;
    
    int maxJumlah = 0;
    _produkTerlaris.forEach((nama, jumlah) {
      if (jumlah > maxJumlah) {
        maxJumlah = jumlah;
      }
    });
    return maxJumlah;
  }

  Future<void> _pilihTanggal() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      await _loadLaporan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LAPORAN HARIAN'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pilihTanggal,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _transaksi.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.receipt, size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        'Tidak ada transaksi\n${DateFormat('dd/MM/yyyy').format(_selectedDate)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Card Total Penjualan
                      Card(
                        color: Colors.green.shade50,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              const Text(
                                'TOTAL PENJUALAN',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Rp ${NumberFormat('#,###').format(_totalPenjualan)}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('dd MMMM yyyy').format(_selectedDate),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Card Statistik
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildInfoRow('Total Transaksi', '$_totalTransaksi x'),
                              const Divider(),
                              _buildInfoRow('Produk Terlaris', _namaTerlaris),
                              _buildInfoRow('Jumlah Terjual', '$_jumlahTerlaris pcs'),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Header Detail Transaksi
                      const Row(
                        children: [
                          Icon(Icons.history, size: 20, color: Colors.brown),
                          SizedBox(width: 8),
                          Text(
                            'DETAIL TRANSAKSI',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // List Detail Transaksi
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _transaksi.length,
                        itemBuilder: (context, index) {
                          final t = _transaksi[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.brown.shade100,
                                child: const Icon(Icons.receipt, color: Colors.brown),
                              ),
                              title: Text(
                                DateFormat('HH:mm').format(t.tanggal),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${t.items.split('\n').length} item',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Text(
                                'Rp ${NumberFormat('#,###').format(t.total)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.brown,
                                ),
                              ),
                              onTap: () {
                                _showDetailDialog(t);
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(Transaksi transaksi) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.receipt, color: Colors.brown),
              const SizedBox(width: 8),
              const Text('Detail Transaksi'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(transaksi.tanggal)}',
              ),
              const SizedBox(height: 12),
              const Divider(),
              const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(transaksi.items),
              const SizedBox(height: 12),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:'),
                  Text(
                    'Rp ${NumberFormat('#,###').format(transaksi.total)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Bayar:'),
                  Text('Rp ${NumberFormat('#,###').format(transaksi.bayar)}'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Kembali:'),
                  Text('Rp ${NumberFormat('#,###').format(transaksi.kembali)}'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}
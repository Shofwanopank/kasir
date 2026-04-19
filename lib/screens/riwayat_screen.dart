import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/transaksi.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  List<Transaksi> _transaksi = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransaksi();
  }

  Future<void> _loadTransaksi() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper().getAllTransaksi();
    setState(() {
      _transaksi = data;
      _isLoading = false;
    });
  }

  Future<void> _filterByDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _isLoading = true;
      });
      final data = await DatabaseHelper().getTransaksiByDate(date);
      setState(() {
        _transaksi = data;
        _isLoading = false;
      });
    }
  }

  void _showDetail(Transaksi transaksi) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Transaksi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(transaksi.tanggal)}'),
            const SizedBox(height: 8),
            const Divider(),
            Text('Items:\n${transaksi.items}'),
            const Divider(),
            Text('Total: Rp ${NumberFormat('#,###').format(transaksi.total)}'),
            Text('Bayar: Rp ${NumberFormat('#,###').format(transaksi.bayar)}'),
            Text('Kembali: Rp ${NumberFormat('#,###').format(transaksi.kembali)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: const Color(0xFF8B4513),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _filterByDate,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransaksi,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Row(
              children: [
                const Icon(Icons.calendar_today),
                const SizedBox(width: 8),
                Text('Filter Tanggal: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}'),
                const Spacer(),
                TextButton.icon(
                  onPressed: _filterByDate,
                  icon: const Icon(Icons.edit),
                  label: const Text('Ganti'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _transaksi.isEmpty
                    ? const Center(child: Text('Belum ada transaksi'))
                    : ListView.builder(
                        itemCount: _transaksi.length,
                        itemBuilder: (context, index) {
                          final t = _transaksi[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: ListTile(
                              leading: const Icon(Icons.receipt),
                              title: Text(DateFormat('HH:mm').format(t.tanggal)),
                              subtitle: Text('${t.items.split('\n').length} item'),
                              trailing: Text(
                                'Rp ${NumberFormat('#,###').format(t.total)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              onTap: () => _showDetail(t),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/models.dart';

class InputTransaksiScreen extends StatefulWidget {
  const InputTransaksiScreen({Key? key}) : super(key: key);

  @override
  State<InputTransaksiScreen> createState() => _InputTransaksiScreenState();
}

class _InputTransaksiScreenState extends State<InputTransaksiScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Layanan> _layananTersedia = [];
  final List<CartItem> _keranjang = [];
  int _totalHarga = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLayanan();
  }

  Future<void> _loadLayanan() async {
    setState(() => _isLoading = true);
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('layanan', orderBy: 'nama_layanan ASC');
    setState(() {
      _layananTersedia = maps.map((map) => Layanan.fromMap(map)).toList();
      _isLoading = false;
    });
  }

  void _tambahKeKeranjang(Layanan layanan) {
    setState(() {
      int index = _keranjang.indexWhere((item) => item.layanan.idLayanan == layanan.idLayanan);
      if (index != -1) {
        _keranjang[index].qty++;
      } else {
        _keranjang.add(CartItem(layanan: layanan));
      }
      _hitungTotal();
    });
  }

  void _kurangiDariKeranjang(int index) {
    setState(() {
      if (_keranjang[index].qty > 1) {
        _keranjang[index].qty--;
      } else {
        _keranjang.removeAt(index);
      }
      _hitungTotal();
    });
  }

  void _hitungTotal() {
    _totalHarga = _keranjang.fold(0, (sum, item) => sum + (item.layanan.harga * item.qty));
  }

  Future<void> _simpanTransaksi() async {
    if (_keranjang.isEmpty) return;

    final db = await _dbHelper.database;
    final now = DateTime.now();

    await db.transaction((txn) async {
      final idTransaksi = await txn.insert('transaksi', {
        'tanggal_transaksi': now.toIso8601String(),
        'id_kasir': 1,
        'total': _totalHarga,
      });

      for (var item in _keranjang) {
        await txn.insert('detail_transaksi', {
          'id_transaksi': idTransaksi,
          'id_layanan': item.layanan.idLayanan,
          'subtotal': item.layanan.harga * item.qty,
        });
      }
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Transaksi Berhasil Disimpan', style: GoogleFonts.inter()),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Transaksi')),
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _layananTersedia.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final layanan = _layananTersedia[index];
                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: InkWell(
                    onTap: () => _tambahKeKeranjang(layanan),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  layanan.namaLayanan,
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15, color: const Color(0xFF0F172A)),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatCurrency(layanan.harga),
                                  style: GoogleFonts.inter(color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add_rounded, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(width: 1, color: const Color(0xFFE2E8F0)),
          Expanded(
            flex: 4,
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shopping_cart_outlined, color: Color(0xFF0F172A)),
                        const SizedBox(width: 12),
                        Text('Rincian Pesanan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _keranjang.isEmpty
                        ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text('Bagian keranjang masih kosong', style: GoogleFonts.poppins(color: Colors.grey[500])),
                        ],
                      ),
                    )
                        : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _keranjang.length,
                      separatorBuilder: (context, index) => const Divider(height: 24),
                      itemBuilder: (context, index) {
                        final item = _keranjang[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.layanan.namaLayanan, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text(_formatCurrency(item.layanan.harga * item.qty), style: GoogleFonts.inter(color: const Color(0xFF10B981), fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 16),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    onPressed: () => _kurangiDariKeranjang(index),
                                  ),
                                  Text('${item.qty}', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 16),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    onPressed: () => _tambahKeKeranjang(item.layanan),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('TOTAL TAGIHAN', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                            Text(
                              _formatCurrency(_totalHarga),
                              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 24, color: const Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _keranjang.isEmpty ? null : _simpanTransaksi,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            backgroundColor: const Color(0xFF0F172A),
                            disabledBackgroundColor: const Color(0xFFE2E8F0),
                          ),
                          child: const Text('PROSES PEMBAYARAN'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
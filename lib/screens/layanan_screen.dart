import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/models.dart';

class LayananScreen extends StatefulWidget {
  const LayananScreen({Key? key}) : super(key: key);

  @override
  State<LayananScreen> createState() => _LayananScreenState();
}

class _LayananScreenState extends State<LayananScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Layanan> _layananList = [];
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
      _layananList = maps.map((map) => Layanan.fromMap(map)).toList();
      _isLoading = false;
    });
  }

  Future<void> _hapusLayanan(int id) async {
    final db = await _dbHelper.database;
    await db.delete('layanan', where: 'id_layanan = ?', whereArgs: [id]);
    _loadLayanan();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Layanan berhasil dihapus', style: GoogleFonts.inter()),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _konfirmasiHapus(Layanan layanan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Layanan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Yakin ingin menghapus ${layanan.namaLayanan}?', style: GoogleFonts.inter()),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('BATAL', style: GoogleFonts.inter(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () {
              Navigator.pop(context);
              _hapusLayanan(layanan.idLayanan!);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  void _tampilkanFormLayanan({Layanan? layanan}) {
    final isEdit = layanan != null;
    final formKey = GlobalKey<FormState>();
    final namaController = TextEditingController(text: isEdit ? layanan.namaLayanan : '');
    final hargaController = TextEditingController(text: isEdit ? layanan.harga.toString() : '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24, right: 24, top: 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  isEdit ? 'Edit Layanan' : 'Tambah Layanan Baru',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama Layanan'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: hargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Harga (Rp)', prefixText: 'Rp '),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Harga wajib diisi';
                    if (int.tryParse(value) == null) return 'Harga harus berupa angka';
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final db = await _dbHelper.database;
                      final data = {
                        'nama_layanan': namaController.text.trim(),
                        'harga': int.parse(hargaController.text.trim()),
                      };

                      if (isEdit) {
                        await db.update('layanan', data, where: 'id_layanan = ?', whereArgs: [layanan.idLayanan]);
                      } else {
                        await db.insert('layanan', data);
                      }

                      if (!mounted) return;
                      Navigator.pop(context);
                      _loadLayanan();
                    }
                  },
                  child: Text(isEdit ? 'SIMPAN PERUBAHAN' : 'TAMBAH LAYANAN'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Layanan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _layananList.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('Belum ada layanan', style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w600)),
          ],
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _layananList.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final layanan = _layananList[index];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              title: Text(
                layanan.namaLayanan,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _formatCurrency(layanan.harga),
                  style: GoogleFonts.inter(
                    color: const Color(0xFF10B981),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: Color(0xFF3B82F6)),
                    onPressed: () => _tampilkanFormLayanan(layanan: layanan),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_rounded, color: Color(0xFFEF4444)),
                    onPressed: () => _konfirmasiHapus(layanan),
                    tooltip: 'Hapus',
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        onPressed: () => _tampilkanFormLayanan(),
        icon: const Icon(Icons.add),
        label: Text('Tambah', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
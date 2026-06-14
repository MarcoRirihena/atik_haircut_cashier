import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../database/database_helper.dart';

class LaporanPdfScreen extends StatelessWidget {
  const LaporanPdfScreen({Key? key}) : super(key: key);

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();
    final db = await DatabaseHelper().database;

    final List<Map<String, dynamic>> transaksi = await db.rawQuery('SELECT * FROM transaksi ORDER BY tanggal_transaksi DESC');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text('LAPORAN PENDAPATAN ATIK HAIRCUT', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text('Dicetak pada: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}'),
              ),
              pw.SizedBox(height: 24),
              pw.Table.fromTextArray(
                context: context,
                headers: ['ID Transaksi', 'Tanggal', 'Total (Rp)'],
                data: transaksi.map((trx) {
                  final date = DateTime.parse(trx['tanggal_transaksi']);
                  return [
                    'TRX-${trx['id_transaksi']}',
                    DateFormat('dd-MM-yyyy HH:mm').format(date),
                    NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0).format(trx['total'])
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cetak Laporan PDF', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF1E293B),
      ),
      body: PdfPreview(
        build: (format) => _generatePdf(),
        allowPrinting: true,
        allowSharing: true,
      ),
    );
  }
}
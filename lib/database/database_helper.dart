import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<dynamic> get database async {
    if (kIsWeb) {
      return MockWebDatabase();
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'atik_haircut_v2.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE kasir (
        id_kasir INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_kasir TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE layanan (
        id_layanan INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_layanan TEXT NOT NULL,
        harga INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transaksi (
        id_transaksi INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal_transaksi TEXT NOT NULL,
        id_kasir INTEGER,
        total INTEGER NOT NULL,
        FOREIGN KEY (id_kasir) REFERENCES kasir (id_kasir)
      )
    ''');

    await db.execute('''
      CREATE TABLE detail_transaksi (
        id_detail INTEGER PRIMARY KEY AUTOINCREMENT,
        id_transaksi INTEGER,
        id_layanan INTEGER,
        subtotal INTEGER NOT NULL,
        FOREIGN KEY (id_transaksi) REFERENCES transaksi (id_transaksi),
        FOREIGN KEY (id_layanan) REFERENCES layanan (id_layanan)
      )
    ''');

    await db.insert('kasir', {'nama_kasir': 'admin', 'password': 'admin'});
    await db.insert('layanan', {'nama_layanan': 'Cukur Dewasa Premium', 'harga': 50000});
    await db.insert('layanan', {'nama_layanan': 'Cukur Anak', 'harga': 35000});
    await db.insert('layanan', {'nama_layanan': 'Cuci Rambut & Styling', 'harga': 20000});
    await db.insert('layanan', {'nama_layanan': 'Shaving / Cukur Kumis', 'harga': 15000});
    await db.insert('layanan', {'nama_layanan': 'Hair Color / Cat Rambut', 'harga': 150000});
  }
}

// ENGINE MEMORI TIRUAN UNTUK JALAN DI EDGE WEB
class MockWebDatabase {
  static List<Map<String, dynamic>> kasirTable = [
    {'nama_kasir': 'admin', 'password': 'admin'}
  ];

  static List<Map<String, dynamic>> layananTable = [
    {'id_layanan': 1, 'nama_layanan': 'Cukur Dewasa Premium', 'harga': 50000},
    {'id_layanan': 2, 'nama_layanan': 'Cukur Anak', 'harga': 35000},
    {'id_layanan': 3, 'nama_layanan': 'Cuci Rambut & Styling', 'harga': 20000},
    {'id_layanan': 4, 'nama_layanan': 'Shaving / Cukur Kumis', 'harga': 15000},
    {'id_layanan': 5, 'nama_layanan': 'Hair Color / Cat Rambut', 'harga': 150000},
  ];

  static List<Map<String, dynamic>> transaksiTable = [];
  static List<Map<String, dynamic>> detailTable = [];

  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<Object?>? whereArgs, String? orderBy}) async {
    if (table == 'kasir') {
      if (whereArgs != null && whereArgs.length >= 2) {
        return kasirTable.where((k) => k['nama_kasir'] == whereArgs[0] && k['password'] == whereArgs[1]).toList();
      }
      return kasirTable;
    }
    if (table == 'layanan') return layananTable;
    if (table == 'transaksi') return transaksiTable;
    return [];
  }

  Future<List<Map<String, dynamic>>> rawQuery(String query, [List<Object?>? arguments]) async {
    if (query.contains('SUM(total)')) {
      int sum = transaksiTable.fold(0, (prev, element) => prev + (element['total'] as int));
      return [{'total_pendapatan': sum, 'jumlah': transaksiTable.length}];
    }
    if (query.contains('FROM transaksi')) {
      return List.from(transaksiTable.reversed);
    }
    return [];
  }

  Future<int> insert(String table, Map<String, dynamic> values) async {
    Map<String, dynamic> mutableValues = Map.from(values);
    if (table == 'layanan') {
      mutableValues['id_layanan'] = layananTable.length + 1;
      layananTable.add(mutableValues);
    } else if (table == 'transaksi') {
      mutableValues['id_transaksi'] = transaksiTable.length + 1;
      transaksiTable.add(mutableValues);
      return mutableValues['id_transaksi'];
    } else if (table == 'detail_transaksi') {
      mutableValues['id_detail'] = detailTable.length + 1;
      detailTable.add(mutableValues);
    }
    return 1;
  }

  Future<int> update(String table, Map<String, dynamic> values, {String? where, List<Object?>? whereArgs}) async {
    if (table == 'layanan' && whereArgs != null) {
      int idx = layananTable.indexWhere((l) => l['id_layanan'] == whereArgs[0]);
      if (idx != -1) {
        layananTable[idx] = {
          'id_layanan': whereArgs[0],
          'nama_layanan': values['nama_layanan'],
          'harga': values['harga']
        };
      }
    }
    return 1;
  }

  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) async {
    if (table == 'layanan' && whereArgs != null) {
      layananTable.removeWhere((l) => l['id_layanan'] == whereArgs[0]);
    }
    return 1;
  }

  Future<void> transaction(Future<void> Function(dynamic txn) action) async {
    await action(this);
  }
}
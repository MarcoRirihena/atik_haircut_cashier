class Layanan {
  final int? idLayanan;
  final String namaLayanan;
  final int harga;

  Layanan({
    this.idLayanan,
    required this.namaLayanan,
    required this.harga,
  });

  Map<String, dynamic> toMap() {
    return {
      if (idLayanan != null) 'id_layanan': idLayanan,
      'nama_layanan': namaLayanan,
      'harga': harga,
    };
  }

  factory Layanan.fromMap(Map<String, dynamic> map) {
    return Layanan(
      idLayanan: map['id_layanan'],
      namaLayanan: map['nama_layanan'],
      harga: map['harga'],
    );
  }
}

class Transaksi {
  final int? idTransaksi;
  final String tanggalTransaksi;
  final int? idKasir;
  final int total;

  Transaksi({
    this.idTransaksi,
    required this.tanggalTransaksi,
    this.idKasir,
    required this.total,
  });

  Map<String, dynamic> toMap() {
    return {
      if (idTransaksi != null) 'id_transaksi': idTransaksi,
      'tanggal_transaksi': tanggalTransaksi,
      'id_kasir': idKasir,
      'total': total,
    };
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      idTransaksi: map['id_transaksi'],
      tanggalTransaksi: map['tanggal_transaksi'],
      idKasir: map['id_kasir'],
      total: map['total'],
    );
  }
}

class DetailTransaksi {
  final int? idDetail;
  final int? idTransaksi;
  final int? idLayanan;
  final int subtotal;

  DetailTransaksi({
    this.idDetail,
    this.idTransaksi,
    this.idLayanan,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      if (idDetail != null) 'id_detail': idDetail,
      'id_transaksi': idTransaksi,
      'id_layanan': idLayanan,
      'subtotal': subtotal,
    };
  }

  factory DetailTransaksi.fromMap(Map<String, dynamic> map) {
    return DetailTransaksi(
      idDetail: map['id_detail'],
      idTransaksi: map['id_transaksi'],
      idLayanan: map['id_layanan'],
      subtotal: map['subtotal'],
    );
  }
}

class CartItem {
  final Layanan layanan;
  int qty;
  CartItem({required this.layanan, this.qty = 1});
}
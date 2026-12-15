/// Satu baris riwayat barang masuk / keluar.
class StockLog {
  const StockLog({
    this.id,
    required this.stockId,
    required this.name,
    required this.type,
    required this.quantity,
    required this.note,
    required this.date,
  });

  static const String incoming = 'masuk';
  static const String outgoing = 'keluar';

  final int? id;
  final int stockId;
  final String name;
  final String type;
  final int quantity;
  final String note;
  final DateTime date;

  bool get isIncoming => type == incoming;

  factory StockLog.fromMap(Map<String, Object?> map) {
    return StockLog(
      id: map['id'] as int?,
      stockId: map['stok_id'] as int,
      name: map['nama'] as String,
      type: map['tipe'] as String,
      quantity: map['jumlah'] as int,
      note: map['catatan'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['tanggal'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'stok_id': stockId,
      'nama': name,
      'tipe': type,
      'jumlah': quantity,
      'catatan': note,
      'tanggal': date.millisecondsSinceEpoch,
    };
  }
}

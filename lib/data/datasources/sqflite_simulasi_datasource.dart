import 'package:path/path.dart';

import 'package:sqflite/sqflite.dart' as sqflite;

import 'simulasi_datasource.dart';

class SqfliteSimulasiDatasource implements SimulasiDatasource {
  static const String _namaDb = 'pas_beli.db';
  static const String _tabel = 'simulasi_rumah';

  sqflite.Database? _db;

  Future<sqflite.Database> get _database async {
    final sudahAda = _db;
    if (sudahAda != null) return sudahAda;
    final lokasi = join(await sqflite.getDatabasesPath(), _namaDb);
    final baru = await sqflite.openDatabase(
      lokasi,
      version: 1,
      onCreate: (db, versi) async {
        await db.execute('''
create table $_tabel (
id integer primary key autoincrement,
nama_simulasi text not null,
penghasilan integer not null,
harga_rumah integer not null,
uang_muka integer not null,
tenor integer not null,
bunga real not null,
pengeluaran_wajib integer not null,
cicilan integer not null,
status_mampu integer not null,
waktu_dibuat text not null
)
''');
      },
    );
    _db = baru;
    return baru;
  }

  @override
  Future<List<Map<String, dynamic>>> ambilSemua() async {
    final db = await _database;
    return db.query(_tabel, orderBy: 'id asc');
  }

  @override
  Future<Map<String, dynamic>?> ambilById(int id) async {
    final db = await _database;
    final hasil = await db.query(
      _tabel,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (hasil.isEmpty) return null;
    return hasil.first;
  }

  @override
  Future<int> tambah(Map<String, dynamic> data) async {
    final db = await _database;
    final salinan = Map<String, dynamic>.of(data)..remove('id');
    return db.insert(_tabel, salinan);
  }

  @override
  Future<int> ubah(int id, Map<String, dynamic> data) async {
    final db = await _database;
    return db.update(_tabel, data, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> hapus(int id) async {
    final db = await _database;
    return db.delete(_tabel, where: 'id = ?', whereArgs: [id]);
  }
}

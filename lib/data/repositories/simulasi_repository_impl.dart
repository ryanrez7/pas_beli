import '../../models/simulasi_rumah.dart';
import '../datasources/simulasi_datasource.dart';
import 'repository_pesangagal.dart';
import 'simulasi_repository.dart';

class SimulasiRepositoryImpl implements SimulasiRepository {
  final SimulasiDatasource _datasource;

  SimulasiRepositoryImpl(this._datasource);

  /// Menjalankan operasi, lalu mengubah error teknis (sqflite dll)
  /// menjadi RepositoryPesanGagal supaya ViewModel cukup menangkap satu jenis.
  Future<T> _jalankan<T>(Future<T> Function() operasi, String pesan) async {
    try {
      return await operasi();
    } on RepositoryPesanGagal {
      rethrow; // sudah berupa exception kita, teruskan apa adanya
    } catch (_) {
      throw RepositoryPesanGagal(pesan);
    }
  }

  @override
  Future<List<SimulasiRumah>> ambilSemua() {
    return _jalankan(() async {
      final daftarMap = await _datasource.ambilSemua();
      return daftarMap.map(SimulasiRumah.fromMap).toList();
    }, 'Gagal memuat riwayat simulasi');
  }

  @override
  Future<SimulasiRumah?> ambilById(int id) {
    return _jalankan(() async {
      final map = await _datasource.ambilById(id);
      if (map == null) return null;
      return SimulasiRumah.fromMap(map);
    }, 'Gagal memuat data simulasi');
  }

  @override
  Future<int> tambah(SimulasiRumah simulasi) {
    return _jalankan(
      () => _datasource.tambah(simulasi.toMap()),
      'Gagal menyimpan simulasi',
    );
  }

  @override
  Future<void> ubah(SimulasiRumah simulasi) {
    return _jalankan(() async {
      final id = simulasi.id;
      if (id == null) {
        throw const RepositoryPesanGagal('Data tidak ditemukan');
      }
      final jumlahBerubah = await _datasource.ubah(id, simulasi.toMap());
      if (jumlahBerubah == 0) {
        throw const RepositoryPesanGagal('Data tidak ditemukan');
      }
    }, 'Gagal mengubah simulasi');
  }

  @override
  Future<void> hapus(int id) {
    return _jalankan(() async {
      final jumlahTerhapus = await _datasource.hapus(id);
      if (jumlahTerhapus == 0) {
        throw const RepositoryPesanGagal('Data tidak ditemukan');
      }
    }, 'Gagal menghapus simulasi');
  }
}

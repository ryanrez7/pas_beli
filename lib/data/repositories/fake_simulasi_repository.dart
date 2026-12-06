import '../../models/simulasi_rumah.dart';
import 'repository_pesangagal.dart';
import 'simulasi_repository.dart';

class FakeSimulasiRepository implements SimulasiRepository {
  final List<SimulasiRumah> _data = [];
  int _idBerikutnya = 1;

  /// Kalau true, semua method melempar exception.
  /// Berguna untuk menguji tampilan error di ViewModel.
  bool sengajaGagal;

  FakeSimulasiRepository({this.sengajaGagal = false});

  void _cekGagal() {
    if (sengajaGagal) {
      throw const RepositoryPesanGagal('Operasi gagal (simulasi error)');
    }
  }

  @override
  Future<List<SimulasiRumah>> ambilSemua() async {
    _cekGagal();
    return List.unmodifiable(_data);
  }

  @override
  Future<SimulasiRumah?> ambilById(int id) async {
    _cekGagal();
    for (final item in _data) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<int> tambah(SimulasiRumah simulasi) async {
    _cekGagal();
    final idBaru = _idBerikutnya++;
    _data.add(
      SimulasiRumah(
        id: idBaru,
        namaSimulasi: simulasi.namaSimulasi,
        penghasilan: simulasi.penghasilan,
        hargaRumah: simulasi.hargaRumah,
        uangMuka: simulasi.uangMuka,
        tenor: simulasi.tenor,
        bunga: simulasi.bunga,
        pengeluaranWajib: simulasi.pengeluaranWajib,
        cicilan: simulasi.cicilan,
        statusMampu: simulasi.statusMampu,
        waktuDibuat: simulasi.waktuDibuat,
      ),
    );
    return idBaru;
  }

  @override
  Future<void> ubah(SimulasiRumah simulasi) async {
    _cekGagal();
    final index = _data.indexWhere((e) => e.id == simulasi.id);
    if (index == -1) {
      throw const RepositoryPesanGagal('Data tidak ditemukan');
    }
    _data[index] = simulasi;
  }

  @override
  Future<void> hapus(int id) async {
    _cekGagal();
    final index = _data.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw const RepositoryPesanGagal('Data tidak ditemukan');
    }
    _data.removeAt(index);
  }
}

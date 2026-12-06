import '../../models/simulasi_rumah.dart';

abstract class SimulasiRepository {
  Future<List<SimulasiRumah>> ambilSemua();
  Future<SimulasiRumah?> ambilById(int id);
  Future<int> tambah(SimulasiRumah simulasi);
  Future<void> ubah(SimulasiRumah simulasi);
  Future<void> hapus(int id);
}

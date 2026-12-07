abstract class SimulasiDatasource {
  Future<List<Map<String, dynamic>>> ambilSemua();
  Future<Map<String, dynamic>?> ambilById(int id);
  Future<int> tambah(Map<String, dynamic> data);
  Future<int> ubah(int id, Map<String, dynamic> data);
  Future<int> hapus(int id);
}

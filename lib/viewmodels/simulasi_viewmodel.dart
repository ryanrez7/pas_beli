import 'dart:math';
import 'package:flutter/foundation.dart';

import '../models/simulasi_rumah.dart';
import '../data/repositories/simulasi_repository.dart';

// Kondisi tampilan aplikasi
enum StatusTampilan {
  awal,
  loading,
  sukses,
  kosong,
  error,
}

class SimulasiViewModel extends ChangeNotifier {
  final SimulasiRepository repository;

  SimulasiViewModel({required this.repository});

  // State aplikasi
  StatusTampilan status = StatusTampilan.awal;

  List<SimulasiRumah> daftarSimulasi = [];

  String? pesanError;

  SimulasiRumah? simulasiTerpilih;

  // Mengambil seluruh data simulasi
  Future<void> ambilSemuaSimulasi() async {
    status = StatusTampilan.loading;
    pesanError = null;
    notifyListeners();

    try {
      daftarSimulasi = await repository.ambilSemua();

      status = daftarSimulasi.isEmpty
          ? StatusTampilan.kosong
          : StatusTampilan.sukses;
    } catch (e) {
      pesanError = e.toString();
      status = StatusTampilan.error;
    }

    notifyListeners();
  }

  // Mengambil satu simulasi berdasarkan ID
  Future<void> ambilSimulasiById(int id) async {
    status = StatusTampilan.loading;
    pesanError = null;
    notifyListeners();

    try {
      simulasiTerpilih = await repository.ambilById(id);

      if (simulasiTerpilih == null) {
        pesanError = 'Data simulasi tidak ditemukan';
        status = StatusTampilan.error;
      } else {
        status = StatusTampilan.sukses;
      }
    } catch (e) {
      pesanError = e.toString();
      status = StatusTampilan.error;
    }

    notifyListeners();
  }

  // Menghitung cicilan menggunakan metode anuitas
  double hitungCicilan({
    required int hargaRumah,
    required int uangMuka,
    required int tenor,
    required double bunga,
  }) {
    final pokokPinjaman = hargaRumah - uangMuka;
    final jumlahBulan = tenor * 12;
    final bungaBulanan = bunga / 100 / 12;

    if (pokokPinjaman <= 0) return 0;

    if (bungaBulanan == 0) {
      return pokokPinjaman / jumlahBulan;
    }

    final faktor = pow(1 + bungaBulanan, jumlahBulan);

    return pokokPinjaman *
        (bungaBulanan * faktor) /
        (faktor - 1);
  }

  // Validasi input simulasi
  String? validasiInput({
    required String namaSimulasi,
    required int penghasilan,
    required int hargaRumah,
    required int uangMuka,
    required int tenor,
    required double bunga,
    required int pengeluaranWajib,
  }) {
    if (namaSimulasi.trim().isEmpty) {
      return 'Nama simulasi wajib diisi';
    }

    if (penghasilan <= 0) {
      return 'Penghasilan harus lebih dari 0';
    }

    if (hargaRumah <= 0) {
      return 'Harga rumah harus lebih dari 0';
    }

    if (uangMuka < 0) {
      return 'Uang muka tidak boleh negatif';
    }

    if (uangMuka > hargaRumah) {
      return 'Uang muka tidak boleh melebihi harga rumah';
    }

    if (tenor <= 0) {
      return 'Tenor harus lebih dari 0 tahun';
    }

    if (bunga < 0) {
      return 'Bunga tidak boleh negatif';
    }

    if (pengeluaranWajib < 0) {
      return 'Pengeluaran wajib tidak boleh negatif';
    }

    return null;
  }

  // Menentukan apakah pengguna mampu membayar cicilan
  bool tentukanStatusMampu({
    required int penghasilan,
    required double cicilan,
  }) {
    final batasCicilan = penghasilan * 0.30;

    return cicilan <= batasCicilan;
  }

  // Membuat objek simulasi beserta hasil perhitungannya
  SimulasiRumah buatObjekSimulasi({
    required String namaSimulasi,
    required int penghasilan,
    required int hargaRumah,
    required int uangMuka,
    required int tenor,
    required double bunga,
    required int pengeluaranWajib,
  }) {
    final cicilan = hitungCicilan(
      hargaRumah: hargaRumah,
      uangMuka: uangMuka,
      tenor: tenor,
      bunga: bunga,
    );

    return SimulasiRumah(
      namaSimulasi: namaSimulasi.trim(),
      penghasilan: penghasilan,
      hargaRumah: hargaRumah,
      uangMuka: uangMuka,
      tenor: tenor,
      bunga: bunga,
      pengeluaranWajib: pengeluaranWajib,
      cicilan: cicilan.round(),
      statusMampu: tentukanStatusMampu(
        penghasilan: penghasilan,
        cicilan: cicilan,
      ),
      waktuDibuat: DateTime.now(),
    );
  }

  // Menambah simulasi
  Future<bool> tambahSimulasi({
    required String namaSimulasi,
    required int penghasilan,
    required int hargaRumah,
    required int uangMuka,
    required int tenor,
    required double bunga,
    required int pengeluaranWajib,
  }) async {
    final pesan = validasiInput(
      namaSimulasi: namaSimulasi,
      penghasilan: penghasilan,
      hargaRumah: hargaRumah,
      uangMuka: uangMuka,
      tenor: tenor,
      bunga: bunga,
      pengeluaranWajib: pengeluaranWajib,
    );

    if (pesan != null) {
      pesanError = pesan;
      notifyListeners();
      return false;
    }

    status = StatusTampilan.loading;
    pesanError = null;
    notifyListeners();

    try {
      final simulasi = buatObjekSimulasi(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      await repository.tambah(simulasi);
      await ambilSemuaSimulasi();

      return true;
    } catch (e) {
      pesanError = e.toString();
      status = StatusTampilan.error;
      notifyListeners();
      return false;
    }
  }

  // Mengubah simulasi
  Future<bool> ubahSimulasi({
    required SimulasiRumah simulasiLama,
    required String namaSimulasi,
    required int penghasilan,
    required int hargaRumah,
    required int uangMuka,
    required int tenor,
    required double bunga,
    required int pengeluaranWajib,
  }) async {
    final pesan = validasiInput(
      namaSimulasi: namaSimulasi,
      penghasilan: penghasilan,
      hargaRumah: hargaRumah,
      uangMuka: uangMuka,
      tenor: tenor,
      bunga: bunga,
      pengeluaranWajib: pengeluaranWajib,
    );

    if (pesan != null) {
      pesanError = pesan;
      notifyListeners();
      return false;
    }

    status = StatusTampilan.loading;
    pesanError = null;
    notifyListeners();

    try {
      final hasilBaru = buatObjekSimulasi(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      final simulasiDiperbarui = SimulasiRumah(
        id: simulasiLama.id,
        namaSimulasi: hasilBaru.namaSimulasi,
        penghasilan: hasilBaru.penghasilan,
        hargaRumah: hasilBaru.hargaRumah,
        uangMuka: hasilBaru.uangMuka,
        tenor: hasilBaru.tenor,
        bunga: hasilBaru.bunga,
        pengeluaranWajib: hasilBaru.pengeluaranWajib,
        cicilan: hasilBaru.cicilan,
        statusMampu: hasilBaru.statusMampu,
        waktuDibuat: simulasiLama.waktuDibuat,
      );

      await repository.ubah(simulasiDiperbarui);
      await ambilSemuaSimulasi();

      return true;
    } catch (e) {
      pesanError = e.toString();
      status = StatusTampilan.error;
      notifyListeners();
      return false;
    }
  }

  // Menghapus simulasi
  Future<bool> hapusSimulasi(int id) async {
    status = StatusTampilan.loading;
    pesanError = null;
    notifyListeners();

    try {
      await repository.hapus(id);
      await ambilSemuaSimulasi();

      return true;
    } catch (e) {
      pesanError = e.toString();
      status = StatusTampilan.error;
      notifyListeners();
      return false;
    }
  }
}

import 'package:flutter_test/flutter_test.dart';

import 'package:pas_beli/data/repositories/fake_simulasi_repository.dart';
import 'package:pas_beli/viewmodels/simulasi_viewmodel.dart';

void main() {
  late FakeSimulasiRepository repository;
  late SimulasiViewModel viewModel;

  // Data contoh untuk pengujian
  const namaSimulasi = 'Rumah Pertama';
  const penghasilan = 5000000;
  const hargaRumah = 200000000;
  const uangMuka = 40000000;
  const tenor = 15;
  const bunga = 5.0;
  const pengeluaranWajib = 2000000;

  setUp(() {
    repository = FakeSimulasiRepository();
    viewModel = SimulasiViewModel(repository: repository);
  });

  group('Pengujian perhitungan cicilan', () {
    test('Menghitung cicilan dengan bunga anuitas', () {
      final hasil = viewModel.hitungCicilan(
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
      );

      expect(hasil, closeTo(1265000, 3000));
    });

    test('Menghitung cicilan jika bunga 0 persen', () {
      final hasil = viewModel.hitungCicilan(
        hargaRumah: 120000000,
        uangMuka: 20000000,
        tenor: 10,
        bunga: 0,
      );

      expect(hasil, closeTo(833333.33, 0.01));
    });

    test('Cicilan bernilai nol jika uang muka sama dengan harga rumah', () {
      final hasil = viewModel.hitungCicilan(
        hargaRumah: 100000000,
        uangMuka: 100000000,
        tenor: 10,
        bunga: 5,
      );

      expect(hasil, 0);
    });
  });

  group('Pengujian status mampu', () {
    test('Status mampu jika cicilan tepat 30 persen penghasilan', () {
      final hasil = viewModel.tentukanStatusMampu(
        penghasilan: 5000000,
        cicilan: 1500000,
      );

      expect(hasil, isTrue);
    });

    test('Status mampu jika cicilan kurang dari 30 persen', () {
      final hasil = viewModel.tentukanStatusMampu(
        penghasilan: 5000000,
        cicilan: 1200000,
      );

      expect(hasil, isTrue);
    });

    test('Status belum mampu jika cicilan lebih dari 30 persen', () {
      final hasil = viewModel.tentukanStatusMampu(
        penghasilan: 5000000,
        cicilan: 1600000,
      );

      expect(hasil, isFalse);
    });
  });

  group('Pengujian validasi input', () {
    test('Input valid menghasilkan null', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(hasil, isNull);
    });

    test('Nama simulasi tidak boleh kosong', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: ' ',
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(hasil, 'Nama simulasi wajib diisi');
    });

    test('Penghasilan harus lebih dari nol', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: namaSimulasi,
        penghasilan: 0,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(hasil, 'Penghasilan harus lebih dari 0');
    });

    test('Harga rumah harus lebih dari nol', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: 0,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(hasil, 'Harga rumah harus lebih dari 0');
    });

    test('Uang muka tidak boleh melebihi harga rumah', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: 250000000,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(hasil, 'Uang muka tidak boleh melebihi harga rumah');
    });

    test('Tenor harus lebih dari nol', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: 0,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(hasil, 'Tenor harus lebih dari 0 tahun');
    });

    test('Bunga tidak boleh negatif', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: -1,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(hasil, 'Bunga tidak boleh negatif');
    });

    test('Pengeluaran wajib tidak boleh negatif', () {
      final hasil = viewModel.validasiInput(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: -1,
      );

      expect(hasil, 'Pengeluaran wajib tidak boleh negatif');
    });
  });

  group('Pengujian CRUD ViewModel', () {
    test('Daftar simulasi awal berada dalam kondisi kosong', () async {
      await viewModel.ambilSemuaSimulasi();

      expect(viewModel.status, StatusTampilan.kosong);
      expect(viewModel.daftarSimulasi, isEmpty);
    });

    test('Berhasil menambahkan simulasi', () async {
      final berhasil = await viewModel.tambahSimulasi(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(berhasil, isTrue);
      expect(viewModel.status, StatusTampilan.sukses);
      expect(viewModel.daftarSimulasi.length, 1);
      expect(viewModel.daftarSimulasi.first.id, 1);
      expect(viewModel.daftarSimulasi.first.namaSimulasi, namaSimulasi);
    });

    test('Berhasil mengambil simulasi berdasarkan ID', () async {
      await viewModel.tambahSimulasi(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      await viewModel.ambilSimulasiById(1);

      expect(viewModel.status, StatusTampilan.sukses);
      expect(viewModel.simulasiTerpilih?.id, 1);
    });

    test('Berhasil mengubah simulasi dan menghitung ulang hasilnya', () async {
      await viewModel.tambahSimulasi(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      final simulasiLama = viewModel.daftarSimulasi.first;

      final berhasil = await viewModel.ubahSimulasi(
        simulasiLama: simulasiLama,
        namaSimulasi: 'Rumah Kedua',
        penghasilan: 6000000,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(berhasil, isTrue);
      expect(viewModel.daftarSimulasi.first.namaSimulasi, 'Rumah Kedua');
      expect(viewModel.daftarSimulasi.first.id, simulasiLama.id);
    });

    test('Berhasil menghapus simulasi', () async {
      await viewModel.tambahSimulasi(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      final berhasil = await viewModel.hapusSimulasi(1);

      expect(berhasil, isTrue);
      expect(viewModel.status, StatusTampilan.kosong);
      expect(viewModel.daftarSimulasi, isEmpty);
    });
  });

  group('Pengujian penanganan error', () {
    test('ViewModel mengubah state menjadi error jika repository gagal', () async {
      repository.sengajaGagal = true;

      await viewModel.ambilSemuaSimulasi();

      expect(viewModel.status, StatusTampilan.error);
      expect(viewModel.pesanError, contains('Operasi gagal'));
    });

    test('Tambah simulasi gagal jika repository melempar exception', () async {
      repository.sengajaGagal = true;

      final berhasil = await viewModel.tambahSimulasi(
        namaSimulasi: namaSimulasi,
        penghasilan: penghasilan,
        hargaRumah: hargaRumah,
        uangMuka: uangMuka,
        tenor: tenor,
        bunga: bunga,
        pengeluaranWajib: pengeluaranWajib,
      );

      expect(berhasil, isFalse);
      expect(viewModel.status, StatusTampilan.error);
      expect(viewModel.pesanError, contains('Operasi gagal'));
    });
  });
}

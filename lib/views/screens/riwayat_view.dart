import 'package:flutter/material.dart';

import '../simulasi_scope.dart';
import '../../models/simulasi_rumah.dart';

import 'home_view.dart';
import 'simulasi_hasil_view.dart';
import '../../viewmodels/simulasi_viewmodel.dart';

class RiwayatView extends StatelessWidget {
  const RiwayatView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = SimulasiScope.of(context)!;

    return Scaffold(
      backgroundColor: warnaLatar,

      appBar: AppBar(title: const Text('Riwayat simulasi')),

      body: AnimatedBuilder(
        animation: viewModel,
        builder: (context, child) {
          // Kondisi loading ketika data sedang dimuat.
          if (viewModel.status == StatusTampilan.loading &&
              viewModel.daftarSimulasi.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Kondisi error ketika data gagal dimuat.
          if (viewModel.status == StatusTampilan.error &&
              viewModel.daftarSimulasi.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 45, color: Colors.red),

                  const SizedBox(height: 10),

                  Text(
                    (viewModel.pesanError ?? 'Terjadi kesalahan').replaceFirst(
                      'RepositoryPesanGagal: ',
                      '',
                    ),
                    textAlign: TextAlign.center,
                  ),

                  TextButton(
                    onPressed: viewModel.ambilSemuaSimulasi,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          // Kondisi kosong ketika belum ada riwayat.
          if (viewModel.daftarSimulasi.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history, size: 55, color: warnaUtama),

                    SizedBox(height: 12),

                    Text(
                      'Belum ada hitungan',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 7),

                    Text(
                      'Hasil simulasi yang kamu simpan akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            );
          }

          // Kondisi sukses ketika riwayat berhasil dimuat.
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Text(
                  'Tersimpan di perangkatmu',
                  style: TextStyle(color: Colors.black54),
                ),
              ),

              ...viewModel.daftarSimulasi.reversed.map(
                (item) => _KartuRiwayat(item: item),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KartuRiwayat extends StatelessWidget {
  final SimulasiRumah item;

  const _KartuRiwayat({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.namaSimulasi,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),

                Chip(
                  label: Text(item.statusMampu ? 'Aman' : 'Perlu ditinjau'),
                  backgroundColor: item.statusMampu
                      ? const Color(0xFFE2F2E9)
                      : const Color(0xFFFFE9D9),
                ),
              ],
            ),

            Text(
              formatRupiah(item.hargaRumah),
              style: const TextStyle(
                color: warnaUtama,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              '${item.tenor} tahun • '
              '${item.waktuDibuat.day}/'
              '${item.waktuDibuat.month}/'
              '${item.waktuDibuat.year}',
              style: const TextStyle(color: Colors.black54),
            ),

            const Divider(height: 22),

            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SimulasiHasilView(simulasi: item),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Detail'),
                ),

                const Spacer(),

                TextButton.icon(
                  onPressed: () {
                    _konfirmasiHapus(context);
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Hapus',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus riwayat?'),
          content: Text('Simulasi "${item.namaSimulasi}" akan dihapus.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (setuju != true || !context.mounted || item.id == null) {
      return;
    }

    final viewModel = SimulasiScope.of(context)!;
    final berhasil = await viewModel.hapusSimulasi(item.id!);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          berhasil
              ? 'Riwayat berhasil dihapus'
              : (viewModel.pesanError ?? 'Riwayat gagal dihapus').replaceFirst(
                  'RepositoryPesanGagal: ',
                  '',
                ),
        ),
      ),
    );
  }
}

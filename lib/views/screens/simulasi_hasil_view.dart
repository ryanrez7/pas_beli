import 'package:flutter/material.dart';

import '../../models/simulasi_rumah.dart';
import 'home_view.dart';

class SimulasiHasilView extends StatelessWidget {
  final SimulasiRumah simulasi;

  const SimulasiHasilView({super.key, required this.simulasi});

  @override
  Widget build(BuildContext context) {
    final sisaPenghasilan =
        simulasi.penghasilan - simulasi.pengeluaranWajib - simulasi.cicilan;

    final persentase = simulasi.penghasilan == 0
        ? 0.0
        : simulasi.cicilan / simulasi.penghasilan * 100;

    return Scaffold(
      backgroundColor: warnaLatar,

      appBar: AppBar(title: const Text('Hasil simulasi')),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              color: warnaUtama,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Perkiraan cicilan per bulan',
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 10),

                Text(
                  formatRupiah(simulasi.cicilan),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  simulasi.statusMampu
                      ? 'Cicilan berada dalam batas 30% penghasilan.'
                      : 'Cicilan melebihi batas aman 30% penghasilan.',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Rincian simulasi',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          _baris('Nama simulasi', simulasi.namaSimulasi),

          _baris('Harga rumah', formatRupiah(simulasi.hargaRumah)),

          _baris('Uang muka', formatRupiah(simulasi.uangMuka)),

          _baris(
            'Jumlah pinjaman',
            formatRupiah(simulasi.hargaRumah - simulasi.uangMuka),
          ),

          _baris('Tenor', '${simulasi.tenor} tahun'),

          _baris('Bunga per tahun', '${simulasi.bunga}%'),

          _baris('Penghasilan bulanan', formatRupiah(simulasi.penghasilan)),

          _baris('Pengeluaran wajib', formatRupiah(simulasi.pengeluaranWajib)),

          _baris(
            'Porsi cicilan dari gaji',
            '${persentase.toStringAsFixed(1)}%',
          ),

          _baris('Sisa penghasilan', formatRupiah(sisaPenghasilan)),

          const SizedBox(height: 22),

          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: warnaUtama,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.check),
            label: const Text('Selesai'),
          ),

          const SizedBox(height: 12),

          const Text(
            'Perhitungan menggunakan metode anuitas. Nilai aktual dapat berbeda dari penawaran bank.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: const TextStyle(color: Colors.black54)),
            ),

            const SizedBox(width: 12),

            Flexible(
              child: Text(
                nilai,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

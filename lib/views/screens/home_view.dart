import 'package:flutter/material.dart';

import '../simulasi_scope.dart';
import '../../viewmodels/simulasi_viewmodel.dart';
import '../../models/simulasi_rumah.dart';

import 'simulasi_form_view.dart';
import 'simulasi_hasil_view.dart';
import 'riwayat_view.dart';

const Color warnaUtama = Color(0xFF176B4D);
const Color warnaLatar = Color(0xFFF5F7F6);

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _indexHalaman = 0;
  int _kunciForm = 0;

  void _bukaFormulir() {
    setState(() {
      _indexHalaman = 1;
      _kunciForm++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final halaman = [
      _beranda(),
      SimulasiFormView(key: ValueKey(_kunciForm)),
      const RiwayatView(),
      const InfoView(),
    ];

    return Scaffold(
      backgroundColor: warnaLatar,

      body: SafeArea(
        child: IndexedStack(index: _indexHalaman, children: halaman),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexHalaman,
        onDestinationSelected: (index) {
          if (index == 1) {
            _bukaFormulir();
          } else {
            setState(() {
              _indexHalaman = index;
            });
          }
        },
        indicatorColor: warnaUtama.withValues(alpha: 0.13),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Hitung',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'Info'),
        ],
      ),
    );
  }

  Widget _beranda() {
    final viewModel = SimulasiScope.of(context)!;

    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'MAMPU BELI RUMAH',
              style: TextStyle(
                color: warnaUtama,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Halo, calon pemilik rumah!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B25),
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Rencanakan rumah impianmu mulai dari sini.',
              style: TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: warnaUtama,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Wujudkan rencana punya rumah',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Cari tahu perkiraan cicilan dan kemampuan finansialmu sebelum memilih rumah.',
                    style: TextStyle(color: Colors.white70, height: 1.5),
                  ),

                  const SizedBox(height: 20),

                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: warnaUtama,
                    ),
                    onPressed: () {
                      setState(() {
                        _indexHalaman = 1;
                      });
                    },
                    icon: const Icon(Icons.calculate),
                    label: const Text('Mulai hitung'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Menu utama',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _MenuCard(
                    icon: Icons.calculate_outlined,
                    judul: 'Hitung KPR',
                    deskripsi: 'Simulasi cicilan',
                    onTap: () {
                      setState(() {
                        _indexHalaman = 1;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _MenuCard(
                    icon: Icons.history,
                    judul: 'Riwayat',
                    deskripsi: 'Lihat hitungan',
                    onTap: () {
                      setState(() {
                        _indexHalaman = 2;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'Simulasi tersimpan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            // Kondisi loading ketika data masih dimuat.
            if (viewModel.status == StatusTampilan.loading &&
                viewModel.daftarSimulasi.isEmpty)
              const Card(
                elevation: 0,
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            // Kondisi error ketika data gagal dimuat.
            else if (viewModel.status == StatusTampilan.error &&
                viewModel.daftarSimulasi.isEmpty)
              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 34,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        (viewModel.pesanError ?? 'Gagal memuat simulasi')
                            .replaceFirst('RepositoryPesanGagal: ', ''),
                        textAlign: TextAlign.center,
                      ),

                      TextButton.icon(
                        onPressed: viewModel.ambilSemuaSimulasi,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              )
            // Kondisi kosong ketika belum ada simulasi tersimpan.
            else if (viewModel.status == StatusTampilan.kosong ||
                viewModel.daftarSimulasi.isEmpty)
              const _KartuKosong()
            // Kondisi sukses ketika data berhasil dimuat.
            else ...[
              if (viewModel.status == StatusTampilan.loading)
                const LinearProgressIndicator(),

              if (viewModel.status == StatusTampilan.error)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    (viewModel.pesanError ??
                            'Terjadi kesalahan saat memuat data')
                        .replaceFirst('RepositoryPesanGagal: ', ''),
                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              ...viewModel.daftarSimulasi.reversed
                  .take(2)
                  .map(
                    (item) => _RingkasanSimulasi(
                      item: item,
                      onTap: () => _bukaHasil(item),
                    ),
                  ),
            ],

            const SizedBox(height: 25),

            const Text(
              'Tips perencanaan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            const _TipsCard(),
          ],
        );
      },
    );
  }

  void _bukaHasil(SimulasiRumah item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SimulasiHasilView(simulasi: item)),
    );
  }
}

class InfoView extends StatelessWidget {
  const InfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text(
          'Informasi KPR',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        SizedBox(height: 15),

        _TipsCard(),

        SizedBox(height: 15),

        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Simulasi ini merupakan perkiraan untuk edukasi dan perencanaan awal. Suku bunga, biaya, serta persetujuan kredit dapat berbeda pada setiap bank.',
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String deskripsi;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.judul,
    required this.deskripsi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: warnaUtama, size: 30),

              const SizedBox(height: 12),

              Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),

              const SizedBox(height: 4),

              Text(
                deskripsi,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuKosong extends StatelessWidget {
  const _KartuKosong();

  @override
  Widget build(BuildContext context) {
    return const Card(
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.house_outlined, color: warnaUtama, size: 38),

            SizedBox(height: 10),

            Text(
              'Belum ada hitungan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 5),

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
}

class _RingkasanSimulasi extends StatelessWidget {
  final SimulasiRumah item;
  final VoidCallback onTap;

  const _RingkasanSimulasi({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE5F1EB),
          child: Icon(Icons.home_work_outlined, color: warnaUtama),
        ),
        title: Text(
          item.namaSimulasi,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${formatRupiah(item.hargaRumah)} • ${item.tenor} tahun',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  const _TipsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lightbulb_outline, color: warnaUtama, size: 28),

            SizedBox(width: 12),

            Expanded(
              child: Text(
                'Usahakan cicilan rumah tidak melebihi 30% dari penghasilan bulanan agar kebutuhan rutin tetap terpenuhi.',
                style: TextStyle(height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String formatRupiah(num angka) {
  final teks = angka.round().toString();
  final hasil = StringBuffer();

  for (var i = 0; i < teks.length; i++) {
    hasil.write(teks[i]);

    final sisa = teks.length - i - 1;

    if (sisa > 0 && sisa % 3 == 0) {
      hasil.write('.');
    }
  }

  return 'Rp${hasil.toString()}';
}

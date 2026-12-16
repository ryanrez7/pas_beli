import 'package:flutter/material.dart';

import '../simulasi_scope.dart';
import '../../viewmodels/simulasi_viewmodel.dart';
import 'home_view.dart';
import 'simulasi_hasil_view.dart';

class SimulasiFormView extends StatefulWidget {
  const SimulasiFormView({super.key});

  @override
  State<SimulasiFormView> createState() => _SimulasiFormViewState();
}

class _SimulasiFormViewState extends State<SimulasiFormView> {
  final _formKey = GlobalKey<FormState>();

  final _nama = TextEditingController();

  final _penghasilan = TextEditingController();
  final _pengeluaran = TextEditingController();
  final _harga = TextEditingController();
  final _dp = TextEditingController();

  final _bunga = TextEditingController();

  int _tenor = 15;

  @override
  void dispose() {
    _nama.dispose();
    _penghasilan.dispose();
    _pengeluaran.dispose();
    _harga.dispose();
    _dp.dispose();
    _bunga.dispose();

    super.dispose();
  }

  int _angka(TextEditingController controller) {
    return int.tryParse(
          controller.text.replaceAll('.', '').replaceAll(',', '').trim(),
        ) ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaLatar,

      appBar: AppBar(title: const Text('Hitung kemampuan KPR')),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Isi data keuanganmu',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            const Text(
              'Masukkan data untuk memperkirakan cicilan rumah yang sesuai.',
              style: TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 22),

            _field(
              'Nama simulasi',
              _nama,
              angka: false,
              hint: 'Contoh: Rumah pertama',
            ),

            _field(
              'Penghasilan bersih per bulan (Rp)',
              _penghasilan,
              hint: 'Contoh: 7000000',
            ),

            _field(
              'Pengeluaran wajib per bulan (Rp)',
              _pengeluaran,
              hint: 'Contoh: 2500000',
            ),

            _field('Harga rumah (Rp)', _harga, hint: 'Contoh: 250000000'),

            _field('Uang muka / DP (Rp)', _dp, hint: 'Contoh: 50000000'),

            _field(
              'Bunga per tahun (%)',
              _bunga,
              hint: 'Contoh: 8',
              desimal: true,
            ),

            const SizedBox(height: 8),

            const Text(
              'Tenor KPR',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 10, label: Text('10 tahun')),
                ButtonSegment(value: 15, label: Text('15 tahun')),
                ButtonSegment(value: 20, label: Text('20 tahun')),
              ],
              selected: {_tenor},
              onSelectionChanged: (value) {
                setState(() {
                  _tenor = value.first;
                });
              },
            ),

            const SizedBox(height: 25),

            AnimatedBuilder(
              animation: SimulasiScope.of(context)!,
              builder: (context, child) {
                final viewModel = SimulasiScope.of(context)!;
                final sedangMemuat = viewModel.status == StatusTampilan.loading;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      onPressed: sedangMemuat ? null : _simpan,
                      style: FilledButton.styleFrom(
                        backgroundColor: warnaUtama,
                        padding: const EdgeInsets.symmetric(vertical: 17),
                      ),
                      child: sedangMemuat
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text('Hitung kemampuanku'),
                    ),

                    if (viewModel.pesanError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        viewModel.pesanError!.replaceFirst(
                          'RepositoryPesanGagal: ',
                          '',
                        ),
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                );
              },
            ),

            const SizedBox(height: 12),

            const Text(
              'Hasil merupakan perkiraan untuk edukasi, bukan penawaran atau persetujuan kredit dari bank.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool angka = true,
    bool desimal = false,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),

          const SizedBox(height: 8),

          TextFormField(
            controller: controller,
            keyboardType: angka
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Bagian ini wajib diisi';
              }

              if (angka) {
                final nilai = desimal
                    ? double.tryParse(value.replaceAll(',', '.'))
                    : double.tryParse(
                        value.replaceAll('.', '').replaceAll(',', ''),
                      );

                if (nilai == null) {
                  return 'Masukkan angka yang benar';
                }
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final viewModel = SimulasiScope.of(context)!;

    final berhasil = await viewModel.tambahSimulasi(
      namaSimulasi: _nama.text,
      penghasilan: _angka(_penghasilan),
      pengeluaranWajib: _angka(_pengeluaran),
      hargaRumah: _angka(_harga),
      uangMuka: _angka(_dp),
      tenor: _tenor,
      bunga: double.tryParse(_bunga.text.replaceAll(',', '.')) ?? 0,
    );

    if (!mounted) return;

    if (!berhasil) {
      // Pesan validasi dan kegagalan Repository ditampilkan dari ViewModel.
      return;
    }

    final hasil = viewModel.daftarSimulasi.last;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SimulasiHasilView(simulasi: hasil)),
    );
  }
}

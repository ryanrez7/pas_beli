class SimulasiRumah {
  final int? id;
  final String namaSimulasi;
  final int penghasilan;
  final int hargaRumah;
  final int uangMuka;
  final int tenor; //tenor dalam tahun
  final double bunga; //bunga dalam persen pertahun
  final int pengeluaranWajib;
  final int cicilan;
  final bool statusMampu;
  final DateTime waktuDibuat;

  const SimulasiRumah({
    this.id,
    required this.namaSimulasi,
    required this.penghasilan,
    required this.hargaRumah,
    required this.uangMuka,
    required this.tenor,
    required this.bunga,
    required this.pengeluaranWajib,
    required this.cicilan,
    required this.statusMampu,
    required this.waktuDibuat,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nama_simulasi': namaSimulasi,
    'penghasilan': penghasilan,
    'harga_rumah': hargaRumah,
    'uang_muka': uangMuka,
    'tenor': tenor,
    'bunga': bunga,
    'pengeluaran_wajib': pengeluaranWajib,
    'cicilan': cicilan,
    'status_mampu': statusMampu ? 1 : 0,
    'waktu_dibuat': waktuDibuat.toIso8601String(),
  };

  factory SimulasiRumah.fromMap(Map<String, dynamic> map) => SimulasiRumah(
    id: map['id'] as int?,
    namaSimulasi: map['nama_simulasi'] as String,
    penghasilan: map['penghasilan'] as int,
    hargaRumah: map['harga_rumah'] as int,
    uangMuka: map['uang_muka'] as int,
    tenor: map['tenor'] as int,
    bunga: (map['bunga'] as num).toDouble(),
    pengeluaranWajib: map['pengeluaran_wajib'] as int,
    cicilan: map['cicilan'] as int,
    statusMampu: map['status_mampu'] == 1,
    waktuDibuat: DateTime.parse(map['waktu_dibuat'] as String),
  );
}
// uang dalam rupiah tampa titik atau desimal, misal 1000000

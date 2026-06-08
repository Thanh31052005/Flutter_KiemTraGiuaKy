class DiemSinhVien {
  final String maMonHoc;
  final String tenMonHoc;
  final int soTinChi;
  final String hocKy;
  final double diemQuaTrinh;
  final double diemThi;
  final double diemTongKet;

  DiemSinhVien({
    required this.maMonHoc,
    required this.tenMonHoc,
    required this.soTinChi,
    required this.hocKy,
    required this.diemQuaTrinh,
    required this.diemThi,
    required this.diemTongKet,
  });

  factory DiemSinhVien.fromJson(Map<String, dynamic> json) {
    return DiemSinhVien(
      maMonHoc: json['maMonHoc'] ?? '',
      tenMonHoc: json['tenMonHoc'] ?? '',
      soTinChi: json['soTinChi'] ?? 0,
      hocKy: json['hocKy'] ?? '',

      // Hứng dữ liệu điểm an toàn
      diemQuaTrinh: (json['diemQuaTrinh'] as num?)?.toDouble() ?? 0.0,
      diemThi: (json['diemThi'] as num?)?.toDouble() ?? 0.0,
      diemTongKet: (json['diemTongKet'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

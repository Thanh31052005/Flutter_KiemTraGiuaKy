class MonHoc {
  final String maMonHoc;
  final String tenMonHoc;
  final int soTinChi;
  final String phongHoc;
  final int thu;
  final String? gioBatDau;
  final String? gioKetThuc;

  // BỔ SUNG 2 TRƯỜNG TỌA ĐỘ VỊ TRÍ LỚP HỌC
  final double? viTriLopLat;
  final double? viTriLopLng;

  MonHoc({
    required this.maMonHoc,
    required this.tenMonHoc,
    required this.soTinChi,
    required this.phongHoc,
    required this.thu,
    this.gioBatDau,
    this.gioKetThuc,
    this.viTriLopLat,
    this.viTriLopLng,
  });

  factory MonHoc.fromJson(Map<String, dynamic> json) {
    return MonHoc(
      maMonHoc: json['maMonHoc'] ?? json['MaMonHoc'] ?? '',
      tenMonHoc: json['tenMonHoc'] ?? json['TenMonHoc'] ?? '',
      soTinChi: json['soTinChi'] ?? json['SoTinChi'] ?? 0,
      phongHoc: json['phongHoc'] ?? json['PhongHoc'] ?? '',
      thu: json['thu'] ?? json['Thu'] ?? 2,
      gioBatDau: json['gioBatDau']?.toString() ?? json['GioBatDau']?.toString(),
      gioKetThuc:
          json['gioKetThuc']?.toString() ?? json['GioKetThuc']?.toString(),

      // Đọc tọa độ an toàn chống lỗi ép kiểu num sang double
      viTriLopLat: json['viTriLop_Lat'] != null
          ? (json['viTriLop_Lat'] as num).toDouble()
          : (json['ViTriLop_Lat'] != null
                ? (json['ViTriLop_Lat'] as num).toDouble()
                : null),
      viTriLopLng: json['viTriLop_Lng'] != null
          ? (json['viTriLop_Lng'] as num).toDouble()
          : (json['ViTriLop_Lng'] != null
                ? (json['ViTriLop_Lng'] as num).toDouble()
                : null),
    );
  }
}

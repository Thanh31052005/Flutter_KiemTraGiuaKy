class SinhVien {
  final String maSV;
  final String hoTen;
  final String lop;
  final String chuyenNganh;
  final String? hinhAnh; // Ảnh đại diện có thể null

  // Tọa độ nhà riêng dùng cho Câu 4 (Bản đồ)
  final double? nhaRiengLat;
  final double? nhaRiengLng;

  SinhVien({
    required this.maSV,
    required this.hoTen,
    required this.lop,
    required this.chuyenNganh,
    this.hinhAnh,
    this.nhaRiengLat,
    this.nhaRiengLng,
  });

  factory SinhVien.fromJson(Map<String, dynamic> json) {
    return SinhVien(
      // Bắt cả trường hợp JSON trả về chữ hoa hay chữ thường
      maSV: json['maSV'] ?? json['MaSV'] ?? '',
      hoTen: json['hoTen'] ?? json['HoTen'] ?? '',
      lop: json['lop'] ?? json['Lop'] ?? '',
      chuyenNganh: json['chuyenNganh'] ?? json['ChuyenNganh'] ?? '',
      hinhAnh: json['hinhAnh'] ?? json['HinhAnh'],

      // Xử lý tọa độ cẩn thận để tránh lỗi type 'Null' is not a subtype of type 'double'
      nhaRiengLat: json['nhaRieng_Lat'] != null
          ? (json['nhaRieng_Lat'] as num).toDouble()
          : (json['NhaRieng_Lat'] != null
                ? (json['NhaRieng_Lat'] as num).toDouble()
                : null),

      nhaRiengLng: json['nhaRieng_Lng'] != null
          ? (json['nhaRieng_Lng'] as num).toDouble()
          : (json['NhaRieng_Lng'] != null
                ? (json['NhaRieng_Lng'] as num).toDouble()
                : null),
    );
  }
}

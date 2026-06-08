import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  GoogleMapController? _mapController;
  final LatLng _center = const LatLng(10.762622, 106.660172);
  LatLng? _nhaRieng;
  LatLng? _truongHoc;
  double? _khoangCachKm;

  // BIẾN QUẢN LÝ UX VÒNG XOAY CHỜ (CÂU 6.1)
  bool _isMapLoading = true;

  @override
  void initState() {
    super.initState();
    _khoiTaoBanDo();
  }

  // KHỐI LỆNH TRY-CATCH BẮT LỖI TẢI BẢN ĐỒ (CÂU 6.2)
  Future<void> _khoiTaoBanDo() async {
    try {
      // Kiểm tra quyền vị trí trước khi tải
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      // Giả lập độ trễ 1 giây để người dùng thấy rõ vòng xoay chờ (UX)
      await Future.delayed(const Duration(seconds: 1));
    } catch (e) {
      _showErrorSnackBar(
        'Lỗi tải dữ liệu địa lý: Không có kết nối mạng hoặc GPS.',
      );
    } finally {
      if (mounted) {
        setState(() => _isMapLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onMapTapped(LatLng position) {
    setState(() {
      if (_nhaRieng == null) {
        _nhaRieng = position;
        _truongHoc = null;
        _khoangCachKm = null;
      } else if (_truongHoc == null) {
        _truongHoc = position;
        _tinhKhoangCach();
      } else {
        _nhaRieng = position;
        _truongHoc = null;
        _khoangCachKm = null;
      }
    });
  }

  void _tinhKhoangCach() {
    if (_nhaRieng != null && _truongHoc != null) {
      try {
        double distanceInMeters = Geolocator.distanceBetween(
          _nhaRieng!.latitude,
          _nhaRieng!.longitude,
          _truongHoc!.latitude,
          _truongHoc!.longitude,
        );
        setState(() => _khoangCachKm = distanceInMeters / 1000);
      } catch (e) {
        _showErrorSnackBar('Lỗi tính toán địa lý: $e');
      }
    }
  }

  Set<Marker> _taoDanhSachMarkers() {
    Set<Marker> markers = {};
    if (_nhaRieng != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('nha_rieng'),
          position: _nhaRieng!,
          infoWindow: const InfoWindow(title: 'Điểm 1: Nhà Riêng'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      );
    }
    if (_truongHoc != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('truong_hoc'),
          position: _truongHoc!,
          infoWindow: const InfoWindow(title: 'Điểm 2: Trường Học'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bản đồ Đo đạc'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      // CÂU 6.1: HIỂN THỊ VÒNG XOAY CHỜ
      body: _isMapLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.blueAccent),
                  SizedBox(height: 16),
                  Text(
                    'Đang tải dữ liệu bản đồ...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                GoogleMap(
                  onMapCreated: (controller) => _mapController = controller,
                  initialCameraPosition: CameraPosition(
                    target: _center,
                    zoom: 13.0,
                  ),
                  markers: _taoDanhSachMarkers(),
                  onTap: _onMapTapped,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                ),
                if (_nhaRieng != null)
                  Positioned(
                    bottom: 30,
                    left: 20,
                    right: 20,
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'THÔNG TIN ĐO ĐẠC ĐỊA LÝ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const Divider(),
                            Row(
                              children: [
                                const Icon(Icons.home, color: Colors.blue),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _nhaRieng == null
                                        ? 'Hãy chạm bản đồ để chọn Nhà riêng'
                                        : 'Nhà riêng: ${_nhaRieng!.latitude.toStringAsFixed(4)}, ${_nhaRieng!.longitude.toStringAsFixed(4)}',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(Icons.school, color: Colors.red),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _truongHoc == null
                                        ? 'Hãy chạm bản đồ để chọn Trường học'
                                        : 'Trường học: ${_truongHoc!.latitude.toStringAsFixed(4)}, ${_truongHoc!.longitude.toStringAsFixed(4)}',
                                  ),
                                ),
                              ],
                            ),
                            if (_khoangCachKm != null) ...[
                              const Divider(),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.straighten,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Khoảng cách: ${_khoangCachKm!.toStringAsFixed(2)} Km',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

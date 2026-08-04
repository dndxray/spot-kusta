import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';

class CapturedImage {
  final String path;
  const CapturedImage(this.path);
}

class CameraServiceException implements Exception {
  final String message;
  const CameraServiceException(this.message);

  @override
  String toString() => message;
}

class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  final ImagePicker _picker = ImagePicker();

  CameraController? get controller => _controller;
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  Future<void> initialize({
    ResolutionPreset resolution = ResolutionPreset.high,
  }) async {
    try {
      _cameras = await availableCameras();
    } catch (e) {
      throw CameraServiceException('Gagal mengambil daftar kamera: $e');
    }

    if (_cameras.isEmpty) {
      throw const CameraServiceException(
        'Tidak ada kamera yang tersedia pada perangkat ini.',
      );
    }

    await _initController(_cameras[_cameraIndex], resolution);
  }

  Future<void> _initController(
    CameraDescription camera,
    ResolutionPreset resolution,
  ) async {
    final controller = CameraController(
      camera,
      resolution,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();
      _controller = controller;
    } catch (e) {
      throw CameraServiceException('Gagal menginisialisasi kamera: $e');
    }
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    final resolution = _controller?.resolutionPreset ?? ResolutionPreset.high;
    await _controller?.dispose();
    await _initController(_cameras[_cameraIndex], resolution);
  }

  Future<void> handleAppResumed() async {
    if (_cameras.isEmpty) return;
    final resolution = _controller?.resolutionPreset ?? ResolutionPreset.high;
    await _initController(_cameras[_cameraIndex], resolution);
  }

  Future<void> handleAppInactive() async {
    await _controller?.dispose();
    _controller = null;
  }

  Future<CapturedImage> capturePhoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw const CameraServiceException('Kamera belum siap.');
    }
    if (controller.value.isTakingPicture) {
      throw const CameraServiceException(
        'Sedang mengambil foto, tunggu sebentar.',
      );
    }

    try {
      final xfile = await controller.takePicture();
      return CapturedImage(xfile.path);
    } catch (e) {
      throw CameraServiceException('Gagal mengambil foto: $e');
    }
  }
  Future<CapturedImage?> pickFromGallery({int imageQuality = 90}) async {
    try {
      final xfile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: imageQuality,
      );
      if (xfile == null) return null; 
      return CapturedImage(xfile.path);
    } catch (e) {
      throw CameraServiceException('Gagal membuka galeri: $e');
    }
  }

  void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}
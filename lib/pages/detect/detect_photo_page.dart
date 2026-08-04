import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import '../../models/scan_session.dart';
import '../../widgets/step_indicator.dart';
import 'package:image_picker/image_picker.dart' as picker;

class DetectPhotoPage extends StatefulWidget {
  const DetectPhotoPage({super.key});

  @override
  State<DetectPhotoPage> createState() => _DetectPhotoPageState();
}

class _DetectPhotoPageState extends State<DetectPhotoPage> {
  CameraController? _controller;
late List<CameraDescription> _cameras;

bool _isCameraReady = false;
bool _isCapturing = false;

  Future<void> _takePhoto() async {
  if (_controller == null) return;

  if (_isCapturing) return;

  _isCapturing = true;

  final XFile file = await _controller!.takePicture();

  if (!mounted) return;

  context.go(
    '/detect/data',
    extra: ScanSession(
      imagePath: file.path,
    ),
  );

  _isCapturing = false;
}

  @override
  void initState() {
  super.initState();
  _initializeCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }


  Future<void> _pickFromGallery() async {
  final picker.ImagePicker _picker = picker.ImagePicker();

  final picker.XFile? file = await _picker.pickImage(
    source: picker.ImageSource.gallery,
    imageQuality: 90,
  );

  if (file == null || !mounted) return;

  context.go(
    '/detect/data',
    extra: ScanSession(
      imagePath: file.path,
    ),
  );
}

Future<void> _initializeCamera() async {
  _cameras = await availableCameras();

  _controller = CameraController(
    _cameras.first,
    ResolutionPreset.high,
  );

  await _controller!.initialize();

  if (!mounted) return;

  setState(() {
    _isCameraReady = true;
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Foto Kusta',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const StepIndicator(currentStep: 1),
              const SizedBox(height: 24),

              Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      width: 340,
                      height: 520,
                      decoration: BoxDecoration(
                        color: const Color(0xffE5E7EB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: !_isCameraReady
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : CameraPreview(_controller!),
                    ),

                    Positioned(
                      bottom: 20,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.wb_sunny_outlined,
                              size: 18,
                              color: Color(0xff2563EB),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Pastikan\npencahayaan cukup',
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text(
                    'Ambil Foto',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1560D4),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

            
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.upload_outlined),
                  label: const Text(
                    'Upload dari galeri',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffEAF1FF),
                    foregroundColor: const Color(0xff1560D4),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
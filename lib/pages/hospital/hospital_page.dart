import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../services/hospital_service.dart';
import '../../services/location_service.dart';

class HospitalPage extends StatefulWidget {
  const HospitalPage({super.key});

  @override
  State<HospitalPage> createState() => _HospitalPageState();
}

class _HospitalPageState extends State<HospitalPage> {
  final LocationService _locationService = LocationService();
  final HospitalService _hospitalService = HospitalService();
  final MapController _mapController = MapController();
  final PageController _cardController =
      PageController(viewportFraction: 0.88);

  LatLng? _userLocation;
  bool _isLoadingLocation = true;
  String? _locationError;

  List<Hospital> _hospitals = [];
  bool _isLoadingHospitals = false;
  String? _hospitalError;

  int _selectedIndex = 0;
  bool _isSyncingFromMarkerTap = false;

  @override
  void initState() {
    super.initState();
    _loadLocationThenHospitals();
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  Future<void> _loadLocationThenHospitals() async {
    try {
      final position = await _locationService.getCurrentPosition();
      final latLng = LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        _userLocation = latLng;
        _isLoadingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _locationError = e.toString();
        _isLoadingLocation = false;
      });
      return; 
    }

    await _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    final location = _userLocation;
    if (location == null) return;

    setState(() {
      _isLoadingHospitals = true;
      _hospitalError = null;
    });

    try {
      final hospitals = await _hospitalService.searchNearby(
        lat: location.latitude,
        lon: location.longitude,
      );

      if (!mounted) return;
      setState(() {
        _hospitals = hospitals;
        _isLoadingHospitals = false;
        _selectedIndex = 0;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hospitalError = e.toString();
        _isLoadingHospitals = false;
      });
    }
  }

  void _focusMapOn(Hospital hospital) {
    _mapController.move(LatLng(hospital.lat, hospital.lon), 16);
  }

  /// Dipanggil pas marker di peta di-tap → geser card ke RS itu juga.
  void _onMarkerTap(int index, Hospital hospital) {
    _isSyncingFromMarkerTap = true;
    setState(() => _selectedIndex = index);
    _focusMapOn(hospital);
    _cardController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _onCardPageChanged(int index) {
    if (_isSyncingFromMarkerTap) {
      _isSyncingFromMarkerTap = false;
      return;
    }
    setState(() => _selectedIndex = index);
    if (index < _hospitals.length) {
      _focusMapOn(_hospitals[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoadingLocation
          ? const Center(child: CircularProgressIndicator())
          : _locationError != null
              ? _buildLocationError()
              : _buildMapWithCards(),
    );
  }

  Widget _buildMapWithCards() {
    return Stack(
      children: [
     
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _userLocation!,
            initialZoom: 15,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.spot_kusta',
            ),
            MarkerLayer(
              markers: [
              
                Marker(
                  point: _userLocation!,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.my_location,
                    color: Color(0xFF448AF9),
                    size: 32,
                  ),
                ),
           
                for (var i = 0; i < _hospitals.length; i++)
                  Marker(
                    point: LatLng(_hospitals[i].lat, _hospitals[i].lon),
                    width: 42,
                    height: 42,
                    child: GestureDetector(
                      onTap: () => _onMarkerTap(i, _hospitals[i]),
                      child: Icon(
                        Icons.location_on,
                        color: i == _selectedIndex
                            ? const Color(0xffDC2626)
                            : Colors.red.shade300,
                        size: i == _selectedIndex ? 42 : 34,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),

        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          child: _RoundIconButton(
            icon: Icons.arrow_back,
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
        ),

        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          right: 16,
          child: _RoundIconButton(
            icon: Icons.menu,
            onTap: _openHospitalListSheet,
          ),
        ),

        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildBottomArea(),
        ),
      ],
    );
  }

  Widget _buildBottomArea() {
    if (_isLoadingHospitals) {
      return const _InfoPill(
        icon: Icons.search,
        text: 'Mencari fasilitas kesehatan sekitar...',
        showSpinner: true,
      );
    }

    if (_hospitalError != null) {
      return _InfoPill(
        icon: Icons.error_outline,
        text: _hospitalError!,
        actionLabel: 'Coba Lagi',
        onAction: _loadHospitals,
      );
    }

    if (_hospitals.isEmpty) {
      return const _InfoPill(
        icon: Icons.info_outline,
        text: 'Tidak ada fasilitas kesehatan ditemukan di sekitar sini.',
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
      child: SizedBox(
        height: 380, 
        child: PageView.builder(
          controller: _cardController,
          onPageChanged: _onCardPageChanged,
          itemCount: _hospitals.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _HospitalCard(hospital: _hospitals[index]),
            );
          },
        ),
      ),
    );
  }

  void _openHospitalListSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: 400,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Semua Fasilitas Kesehatan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: _hospitals.length,
                    itemBuilder: (context, index) {
                      final h = _hospitals[index];
                      return ListTile(
                        leading: const Icon(Icons.local_hospital, color: Colors.red),
                        title: Text(h.name),
                        subtitle: Text(h.address ?? h.type),
                        onTap: () {
                          Navigator.pop(context);
                          _onMarkerTap(index, h);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLocationError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_locationError!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() => _isLoadingLocation = true);
                _loadLocationThenHospitals();
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: Colors.black87),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool showSpinner;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _InfoPill({
    required this.icon,
    required this.text,
    this.showSpinner = false,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 32),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showSpinner)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(icon, size: 18, color: Colors.grey.shade600),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(text, textAlign: TextAlign.center),
                ),
              ],
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 4),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _HospitalCard extends StatelessWidget {
  final Hospital hospital;

  const _HospitalCard({required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        
          Padding(
            padding: const EdgeInsets.all(12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 165,
                width: double.infinity,
                
                child: hospital.name.contains('Rumah Sakit Nasional Diponegoro')
                    ? Image.asset(
                        'assets/images/rsnd.jpg', 
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xffE5E7EB),
                            child: const Icon(Icons.add, size: 36, color: Colors.grey),
                          );
                        },
                      )
                    : Container(
                     
                      color: const Color(0xffE5E7EB),
                      child: const Icon(
                        Icons.local_hospital,
                        size: 40,
                        color: Colors.grey,
                      ),
                    ),
            ),
          ),
        ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicWidth(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBF4C6), 
                      borderRadius: BorderRadius.circular(30), 
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.check_circle,
                          size: 14,
                          color: Color(0xFF63A35B),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Ada Program P2 Kusta',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF63A35B), 
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  hospital.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),

                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        hospital.address ?? hospital.type,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),

                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Text(
                      'Buka 24 jam',
                      style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF448AF9), 
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24), 
                            ),
                          ),
                          child: const Text(
                            'Rute',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _smallIconButton(
                      icon: Icons.call_outlined,
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    _smallIconButton(
                      icon: Icons.more_horiz,
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallIconButton({required IconData icon, required VoidCallback onTap}) {
    return SizedBox(
      width: 42,
      height: 42,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: const Color(0xFFF8FAFC),
          side: BorderSide(color: Colors.grey.shade200),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Icon(icon, size: 18, color: Colors.grey.shade600),
      ),
    );
  }
}
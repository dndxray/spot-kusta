import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../services/hospital_service.dart';
import '../../services/location_service.dart';
import '../../services/geocoding_service.dart';
import '../history/history_page.dart' show RiskLevel;

class RiskCluster {
  final LatLng position;
  final int count;
  final RiskLevel risk;

  const RiskCluster({
    required this.position,
    required this.count,
    required this.risk,
  });
}

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final LocationService _locationService = LocationService();
  final HospitalService _hospitalService = HospitalService();
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final GeocodingService _geocodingService = GeocodingService();

  Future<void> _searchLocation() async {
    final location = await _geocodingService.searchLocation(
      _searchController.text,
    );

    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lokasi tidak ditemukan")),
      );
      return;
    }

    _mapController.move(location, 12);
  }

  LatLng? _userLocation;
  bool _isLoadingLocation = true;
  String? _locationError;

  List<Hospital> _hospitals = [];
  bool _isLoadingHospitals = false;
  String? _hospitalError;

  bool _showListPanel = false;
  String _searchQuery = '';

  Hospital? _selectedHospital;

  bool _showFilterPanel = false;

  Set<RiskLevel> _activeFilters = {
    RiskLevel.tinggi,
    RiskLevel.sedang,
    RiskLevel.rendah,
  };

  bool get _isAllSelected => _activeFilters.length == RiskLevel.values.length;

  final List<RiskCluster> _clusters = const [
    RiskCluster(position: LatLng(-6.9880, 110.4130), count: 5, risk: RiskLevel.tinggi),
    RiskCluster(position: LatLng(-6.9930, 110.4230), count: 3, risk: RiskLevel.sedang),
    RiskCluster(position: LatLng(-6.9970, 110.4300), count: 7, risk: RiskLevel.tinggi),
    RiskCluster(position: LatLng(-7.0180, 110.4160), count: 2, risk: RiskLevel.sedang),
    RiskCluster(position: LatLng(-7.0230, 110.4290), count: 1, risk: RiskLevel.tinggi),
  ];

  List<RiskCluster> get _visibleClusters =>
      _clusters.where((c) => _activeFilters.contains(c.risk)).toList();

  void _toggleAll(bool? value) {
    setState(() {
      _activeFilters = (value ?? false) ? {...RiskLevel.values} : {};
    });
  }

  void _toggleLevel(RiskLevel level, bool? value) {
    setState(() {
      if (value ?? false) {
        _activeFilters.add(level);
      } else {
        _activeFilters.remove(level);
      }
    });
  }


  @override
  void initState() {
    super.initState();
    _loadLocationThenHospitals();
  }

  @override
  void dispose() {
    _searchController.dispose();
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
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hospitalError = e.toString();
        _isLoadingHospitals = false;
      });
    }
  }

  void _focusOnHospital(Hospital hospital) {
    _mapController.move(LatLng(hospital.lat, hospital.lon), 16);
    setState(() {
      _showListPanel = false;
      _selectedHospital = hospital;
    });
  }

  void _showHospitalPopup(Hospital hospital) {
    setState(() {
      _showListPanel = false;
      _selectedHospital = hospital;
    });
  }

  void _closeHospitalPopup() {
    setState(() => _selectedHospital = null);
  }

  List<Hospital> get _visibleHospitals {
    if (_searchQuery.trim().isEmpty) return _hospitals;
    final q = _searchQuery.trim().toLowerCase();
    return _hospitals.where((h) {
      final name = h.name.toLowerCase();
      final address = (h.address ?? '').toLowerCase();
      return name.contains(q) || address.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoadingLocation
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _locationError != null
              ? _buildLocationError()
              : _buildMapStack(),
    );
  }

  Widget _buildMapStack() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _userLocation!,
            initialZoom: 15,
            onTap: (_, __) => _closeHospitalPopup(),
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
                    color: Colors.blue,
                    size: 32,
                  ),
                ),
                ..._visibleHospitals.map((h) {
                  final isSelected = _selectedHospital == h;
                  return Marker(
                    point: LatLng(h.lat, h.lon),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _showHospitalPopup(h),
                      child: Icon(
                        Icons.local_hospital,
                        color: isSelected ? const Color(0xff2563EB) : Colors.red,
                        size: isSelected ? 38 : 32,
                      ),
                    ),
                  );
                }),
                ..._visibleClusters.map((cluster) => Marker(
                      point: cluster.position,
                      width: 60,
                      height: 60,
                      child: _ClusterBubble(cluster: cluster),
                    )),
              ],
            ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            width: double.infinity,
            color: Colors.white.withValues(alpha: 0.72),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 60,
                child: Center(
                  child: Text(
                    'Peta Sebaran',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff2563EB),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        Positioned(
          top: 100,
          left: 16,
          right: 16,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _searchLocation,
                  child: Icon(Icons.search, color: Colors.grey.shade500),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (_) => _searchLocation(),
                    decoration: InputDecoration(
                      hintText: 'Cari Provinsi/Kota...',
                      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
               
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => setState(() => _showFilterPanel = !_showFilterPanel),
                  child: Icon(
                    Icons.tune,
                    color: _showFilterPanel ? const Color(0xff2563EB) : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showFilterPanel)
          Positioned(
            top: 62,
            right: 16,
            child: _buildFilterPanel(),
          ),

        if (_selectedHospital != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 84,
            child: _buildHospitalPopup(_selectedHospital!),
          ),

        Positioned(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).padding.bottom + 16,
          child: const BottomNavBar(currentIndex: 1),
        ),
      ],
    );
  }
  Widget _buildFilterPanel() {
    return Container(
      width: 220,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _filterCheckboxRow('Semua', _isAllSelected, _toggleAll),
              GestureDetector(
                onTap: () => setState(() => _showFilterPanel = false),
                child: const Icon(Icons.close, size: 20, color: Colors.grey),
              ),
            ],
          ),
          _filterCheckboxRow(
            'Risiko Tinggi',
            _activeFilters.contains(RiskLevel.tinggi),
            (value) => _toggleLevel(RiskLevel.tinggi, value),
          ),
          _filterCheckboxRow(
            'Risiko Sedang',
            _activeFilters.contains(RiskLevel.sedang),
            (value) => _toggleLevel(RiskLevel.sedang, value),
          ),
          _filterCheckboxRow(
            'Risiko Rendah',
            _activeFilters.contains(RiskLevel.rendah),
            (value) => _toggleLevel(RiskLevel.rendah, value),
          ),
        ],
      ),
    );
  }

  Widget _filterCheckboxRow(String label, bool value, ValueChanged<bool?> onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: value,
                activeColor: const Color(0xff2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildHospitalPopup(Hospital hospital) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xffFFE4E4),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.local_hospital, color: Colors.red, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hospital.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  hospital.address ?? hospital.type,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _closeHospitalPopup,
            child: Icon(Icons.close, size: 20, color: Colors.grey.shade500),
          ),
        ],
      ),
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

  Widget _buildHospitalListPanel() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 320),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fasilitas Ditemukan (${_visibleHospitals.length})',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              GestureDetector(
                onTap: () => setState(() => _showListPanel = false),
                child: const Icon(Icons.close, size: 20, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Flexible(child: _buildHospitalListContent()),
        ],
      ),
    );
  }

  Widget _buildHospitalListContent() {
    if (_isLoadingHospitals) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Mencari fasilitas kesehatan sekitar...'),
          ],
        ),
      );
    }

    if (_hospitalError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_hospitalError!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadHospitals,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final hospitals = _visibleHospitals;

    if (hospitals.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Tidak ada fasilitas kesehatan ditemukan.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: hospitals.length,
      itemBuilder: (context, index) {
        final h = hospitals[index];
        return ListTile(
          leading: const Icon(Icons.local_hospital, color: Colors.red),
          title: Text(h.name),
          subtitle: Text(h.address ?? h.type),
          onTap: () => _focusOnHospital(h),
        );
      },
    );
  }
}

class _ClusterBubble extends StatelessWidget {
  final RiskCluster cluster;

  const _ClusterBubble({required this.cluster});

  Color get _solidColor {
    switch (cluster.risk) {
      case RiskLevel.tinggi:
        return const Color(0xffDC2626);
      case RiskLevel.sedang:
        return const Color(0xffF59E0B);
      case RiskLevel.rendah:
        return const Color(0xff16A34A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _solidColor.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: _solidColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '${cluster.count}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
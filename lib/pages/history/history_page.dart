import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/riwayat_model.dart';
import '../../services/riwayat_service.dart';
import '../../widgets/bottom_nav_bar.dart';
enum RiskLevel { tinggi, sedang, rendah }

extension RiskLevelX on RiskLevel {
  String get label {
    switch (this) {
      case RiskLevel.tinggi:
        return 'Resiko Tinggi';
      case RiskLevel.sedang:
        return 'Resiko Sedang';
      case RiskLevel.rendah:
        return 'Resiko Rendah';
    }
  }

  Color get backgroundColor {
    switch (this) {
      case RiskLevel.tinggi:
        return const Color(0xffFEF1F1);
      case RiskLevel.sedang:
        return const Color(0xffFEF4E6);
      case RiskLevel.rendah:
        return const Color(0xffEDF7EF);
    }
  }

  Color get textColor {
    switch (this) {
      case RiskLevel.tinggi:
        return const Color(0xffEA676C);
      case RiskLevel.sedang:
        return const Color(0xffF29C3B);
      case RiskLevel.rendah:
        return const Color(0xff54AB6C);
    }
  }
}

class HistoryItem {
  final String imageUrl;
  final DateTime date;
  final String bodyPart;
  final RiskLevel risk;
  final String note;

  const HistoryItem({
    required this.imageUrl,
    required this.date,
    required this.bodyPart,
    required this.risk,
    required this.note,
  });
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final RiwayatService _riwayatService = RiwayatService();
  

  List<RiwayatModel> _allItems = [];

  bool _isLoading = true;

  String _searchQuery = '';

  String _selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    try {
      final data = await _riwayatService.getAllRiwayat();

      setState(() {
        _allItems = data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        _isLoading = false;
      });
    }
  }

  List<RiwayatModel> get _filteredItems {
    return _allItems.where((item) {
      final matchSearch = _searchQuery.isEmpty ||
          item.bodyPart
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

      final matchFilter = _selectedFilter == 'Semua' ||
          item.riskLevel == _selectedFilter;

      return matchSearch && matchFilter;
    }).toList();
  }

  Color getRiskBackground(String risk) {
    switch (risk) {
      case 'Risiko Tinggi':
        return const Color(0xffFEF1F1);

      case 'Risiko Sedang':
        return const Color(0xffFEF4E6);

      default:
        return const Color(0xffEDF7EF);
    }
  }

  Color getRiskColor(String risk) {
    switch (risk) {
      case 'Risiko Tinggi':
        return const Color(0xffEA676C);

      case 'Risiko Sedang':
        return const Color(0xffF29C3B);

      default:
        return const Color(0xff54AB6C);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                Color(0xff79BCE9),
                Colors.white,
              ],
                stops: [
                0.0,
                0.28,
                ],
              ),
            ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    12,
                  ),
                  child: Column(
                    children: [
                      _buildTopBar(),
                      const SizedBox(height: 14),
                      _buildFilterChips(),
                    ],
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(),
                        )
                      : items.isEmpty
                          ? _buildEmptyState()
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                0,
                                20,
                                120, // <-- sebelumnya 12
                              ),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 14),
                              itemBuilder: (context, index) =>
                                  _buildHistoryCard(
                                context,
                                items[index],
                              ),
                            ),
                          ),
                          ],
                        ),
                      ),
                    ),

                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: MediaQuery.of(context).padding.bottom + 16,
                      child: const BottomNavBar(currentIndex: 2),
                    ),
                  ],
                ),
    );
  }
//belum
  Widget _buildTopBar() {
    return Row(
      children: [
        _circleIconButton(
          icon: Icons.menu,
          onTap: () {
           
          },
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: Colors.grey.shade500,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Cari...',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        _circleIconButton(
          icon: Icons.upload_outlined,
          onTap: () {
            // TODO: export riwayat
          },
        ),
      ],
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 46,
      height: 46,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(
          icon,
          color: Colors.black87,
          size: 22,
        ),
      ),
    );
  }


  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip('Semua'),
          const SizedBox(width: 10),
          _filterChip('Risiko Tinggi'),
          const SizedBox(width: 10),
          _filterChip('Risiko Sedang'),
          const SizedBox(width: 10),
          _filterChip('Risiko Rendah'),
        ],
      ),
    );
  }

  Widget _filterChip(String value) {
    final isSelected = _selectedFilter == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xff008ECF)
              : const Color(0xffE8F7FE),
          borderRadius: BorderRadius.circular(30),
        ),
        alignment: Alignment.center,
        child: Text(
          value,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    RiwayatModel item,
  ) {
    return GestureDetector(
      onTap: () {
        context.go('/history/detail');
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: item.imageUrl != null &&
                      item.imageUrl!.isNotEmpty
                  ? Image.network(
                      item.imageUrl!,
                      width: 92,
                      height: 92,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return Container(
                          width: 92,
                          height: 92,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.image_outlined,
                            color: Colors.grey,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 92,
                      height: 92,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.image_outlined,
                        color: Colors.grey,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _formatDate(
                              item.createdAt?.toDate() ??
                                  DateTime.now(),
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: getRiskBackground(
                            item.riskLevel,
                          ),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.riskLevel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w600,
                            color: getRiskColor(
                              item.riskLevel,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.bodyPart,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.recommendation,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'Tidak ada riwayat yang cocok',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
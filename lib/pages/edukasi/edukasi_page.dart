import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/edukasi_model.dart';
import '../../services/edukasi_service.dart';
import 'edukasi_detail_page.dart';

class EdukasiPage extends StatefulWidget {
  const EdukasiPage({super.key});

  @override
  State<EdukasiPage> createState() => _EdukasiPageState();
}

class _EdukasiPageState extends State<EdukasiPage> {
  final EdukasiService _edukasiService = EdukasiService();

  final TextEditingController _searchController =
  TextEditingController();
  List<EdukasiModel> _artikel = [];
  List<EdukasiModel> _filteredArtikel = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadArtikel();
    _searchController.addListener(() {
      _searchArtikel(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadArtikel() async {
    try {
      setState(() {
        _isLoading = true;
      });
      final data =
          await _edukasiService.getAllArtikel();
      if (!mounted) return;
      setState(() {
        _artikel = data;
        _filteredArtikel = data;
        _isLoading = false;
      });
    } on EdukasiServiceException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Terjadi kesalahan.",
          ),
        ),
      );
    }
  }

  void _searchArtikel(String keyword) {
    if (keyword.trim().isEmpty) {
      setState(() {
        _filteredArtikel = _artikel;
      });
      return;
    }

    final hasil = _artikel.where((artikel) {
      return artikel.judul
              .toLowerCase()
              .contains(keyword.toLowerCase()) ||
          artikel.deskripsi
              .toLowerCase()
              .contains(keyword.toLowerCase()) ||
          artikel.kategori
              .toLowerCase()
              .contains(keyword.toLowerCase());
    }).toList();

    setState(() {
      _filteredArtikel = hasil;
    });
  }

  String formatTanggal(Timestamp? timestamp) {
    if (timestamp == null) {
      return "-";
    }

    return DateFormat(
      "dd MMM yyyy",
      "id_ID",
    ).format(
      timestamp.toDate(),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadArtikel,
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xff1776F7),
                  ),
                )
              : _filteredArtikel.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 180),
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.article_outlined,
                                size: 60,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 12),
                              Text(
                                "Belum ada artikel.",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        18,
                        20,
                        20,
                      ),
                      children: [
                        Row(
                          children: [
                            InkWell(
                              borderRadius:
                                  BorderRadius.circular(50),
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new,
                                  size: 18,
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(28),
                                  border: Border.all(
                                    color:
                                        Colors.grey.shade300,
                                  ),
                                ),
                                child: TextField(
                                  controller:
                                      _searchController,
                                  decoration:
                                      const InputDecoration(
                                    border:
                                        InputBorder.none,
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: Colors.grey,
                                    ),
                                    hintText:
                                        "Cari artikel...",
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        _buildFeaturedArticle(),

                        const SizedBox(height: 34),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Artikel Terbaru",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            Row(
                              children: [
                                const Text(
                                  "Terbaru",
                                  style: TextStyle(
                                    color:
                                        Color(0xff1776F7),
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  color:
                                      Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        ListView.separated(
                          itemCount:
                              _filteredArtikel.length > 1
                                  ? _filteredArtikel
                                          .length -
                                      1
                                  : 0,
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 18),
                          itemBuilder: (context, index) {
                            return _buildArtikelCard(
                              _filteredArtikel[
                                  index + 1],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

  Widget _buildFeaturedArticle() {
    final artikel = _filteredArtikel.first;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EdukasiDetailPage(
              artikel: artikel,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  artikel.gambarUrl,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 45,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                  18, 18, 18, 20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                              0xffE8F2FF),
                          borderRadius:
                              BorderRadius.circular(
                                  30),
                        ),
                        child: const Text(
                          "Unggulan",
                          style: TextStyle(
                            color:
                                Color(0xff1776F7),
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),

                      const Spacer(),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color:
                              Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          splashRadius: 20,
                          icon: const Icon(
                            Icons.bookmark_border,
                            size: 20,
                          ),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  Text(
                    artikel.judul,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    artikel.deskripsi,
                    maxLines: 3,
                    overflow:
                        TextOverflow.ellipsis,
                    style: TextStyle(
                      color:
                          Colors.grey.shade700,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 15,
                        color: Colors.grey,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        formatTanggal(
                            artikel.createdAt),
                        style: TextStyle(
                          color:
                              Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),

                      const Spacer(),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                              0xff1776F7),
                          borderRadius:
                              BorderRadius.circular(
                                  20),
                        ),
                        child: const Row(
                          children: [
                            Text(
                              "Baca",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildArtikelCard(EdukasiModel artikel) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EdukasiDetailPage(
              artikel: artikel,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: artikel.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    artikel.gambarUrl,
                    width: 105,
                    height: 105,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 105,
                      height: 105,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: SizedBox(
                  height: 105,
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xffEEF6FF),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          artikel.kategori,
                          style: const TextStyle(
                            color: Color(0xff1776F7),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        artikel.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Expanded(
                        child: Text(
                          artikel.deskripsi,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 13,
                            color: Colors.grey.shade500,
                          ),

                          const SizedBox(width: 5),

                          Text(
                            formatTanggal(
                              artikel.createdAt,
                            ),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 11,
                            ),
                          ),

                          const Spacer(),

                          Icon(
                            Icons.arrow_forward_ios,
                            size: 15,
                            color: Colors.grey.shade500,
                          ),
                        ],
                      ),
                    ],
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
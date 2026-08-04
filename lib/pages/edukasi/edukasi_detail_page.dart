import 'package:flutter/material.dart';

import '../../models/edukasi_model.dart';


class EdukasiDetailPage extends StatelessWidget {
  final EdukasiModel artikel;

  const EdukasiDetailPage({
    super.key,
    required this.artikel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: CustomScrollView(
        slivers: [

          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.black,
                    size: 18,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ),

            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: artikel.id,
                child: Image.network(
                  artikel.gambarUrl,
                  fit: BoxFit.cover,

                  errorBuilder:
                      (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.image,
                      size: 70,
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22,24,22,30,),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(
                          0xffEAF4FF),
                      borderRadius:
                          BorderRadius.circular(
                              30),
                    ),
                    child: Text(
                      artikel.kategori,
                      style: const TextStyle(
                        color:
                            Color(0xff1776F7),
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    artikel.judul,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight:
                          FontWeight.bold,
                      height: 1.25,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        artikel.createdAt == null
                            ? "-"
                            : artikel.createdAt!
                                .toDate()
                                .day
                                .toString(),

                        style: TextStyle(
                          color:
                              Colors.grey.shade600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {},

                        icon: const Icon(
                          Icons.bookmark_border,
                        ),
                      ),
                      IconButton(onPressed: () {},
                        icon: const Icon(
                          Icons.share_outlined,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),
                                    Text(
                    artikel.isi,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade800,
                      height: 1.9,
                    ),
                    textAlign: TextAlign.justify,
                  ),

                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xffEAF4FF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 22,
                          backgroundColor:
                              Color(0xff1776F7),
                          child: Icon(
                            Icons.lightbulb_outline,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Tahukah Kamu?",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),
                              Text(
                                "Kusta dapat disembuhkan apabila terdeteksi sejak dini dan menjalani pengobatan secara rutin hingga selesai.",
                                style: TextStyle(
                                  color:
                                      Colors.grey.shade700,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
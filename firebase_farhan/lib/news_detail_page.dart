import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart'
    as timeago; // Opsional: tambahkan di pubspec.yaml untuk format waktu

class NewsDetailPage extends StatefulWidget {
  final Map<String, dynamic> news; // Ubah ke dynamic agar aman
  final String newsId; // ID Dokumen untuk menyimpan komentar

  const NewsDetailPage({super.key, required this.news, required this.newsId});

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  final TextEditingController _commentController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Fungsi Kirim Komentar
  void _sendComment() async {
    if (_commentController.text.trim().isEmpty) return;
    if (currentUser == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('news')
          .doc(widget.newsId)
          .collection('comments')
          .add({
            'text': _commentController.text.trim(),
            'userId': currentUser!.uid,
            'userName': currentUser!.displayName ?? 'User', // Ambil nama user
            'userImage':
                currentUser!.photoURL ?? '', // Ambil foto user (jika ada)
            'timestamp': FieldValue.serverTimestamp(),
          });

      _commentController.clear(); // Bersihkan input setelah kirim
      FocusScope.of(context).unfocus(); // Tutup keyboard
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal mengirim komentar: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Menggunakan Column agar Input Field bisa ditaruh di paling bawah (sticky bottom)
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                // --- HEADER GAMBAR ---
                SliverAppBar(
                  expandedHeight: 300,
                  floating: false,
                  pinned: true,
                  backgroundColor: Colors.blue.shade800,
                  iconTheme: const IconThemeData(color: Colors.white),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Hero(
                      tag: widget.news['image'] ?? 'hero-tag',
                      child: Image.network(
                        widget.news['image'] ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, _, __) =>
                            Container(color: Colors.grey),
                      ),
                    ),
                  ),
                ),

                // --- KONTEN BERITA ---
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    transform: Matrix4.translationValues(0, -20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "TRENDING NEWS",
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          widget.news['title'] ?? 'Tanpa Judul',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "Berita Terkini",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                        const Divider(height: 40, thickness: 1),
                        Text(
                          widget.news['description'] ??
                              widget.news['subtitle'] ??
                              '',
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.8,
                            color: Colors.grey[800],
                          ),
                          textAlign: TextAlign.justify,
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          "Komentar",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),

                // --- LIST KOMENTAR (STREAM BUILDER) ---
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('news')
                      .doc(widget.newsId)
                      .collection('comments')
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverToBoxAdapter(
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 10,
                          ),
                          child: Text(
                            "Belum ada komentar. Jadilah yang pertama!",
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      );
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        var comment = snapshot.data!.docs[index];
                        var data = comment.data() as Map<String, dynamic>;

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundImage:
                                    (data['userImage'] != null &&
                                        data['userImage'] != "")
                                    ? NetworkImage(data['userImage'])
                                    : null,
                                child:
                                    (data['userImage'] == null ||
                                        data['userImage'] == "")
                                    ? const Icon(Icons.person, size: 20)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data['userName'] ?? 'User',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        data['text'] ?? '',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }, childCount: snapshot.data!.docs.length),
                    );
                  },
                ),
                // Padding bawah agar list tidak tertutup input field
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          ),

          // --- INPUT FIELD KOMENTAR (STICKY BOTTOM) ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, -2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: "Tulis komentar...",
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _sendComment,
                  child: CircleAvatar(
                    backgroundColor: Colors.blue.shade800,
                    child: const Icon(
                      Icons.send,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

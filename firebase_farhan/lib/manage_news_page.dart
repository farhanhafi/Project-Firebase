import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageNewsPage extends StatefulWidget {
  const ManageNewsPage({super.key});

  @override
  State<ManageNewsPage> createState() => _ManageNewsPageState();
}

class _ManageNewsPageState extends State<ManageNewsPage> {
  // Controller untuk Form Input
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();

  // Fungsi Create / Update Data
  Future<void> _addOrUpdateNews({String? docId}) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(docId == null ? "Tambah Berita" : "Edit Berita"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: "Judul Berita"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _subtitleController,
                  decoration: const InputDecoration(
                    labelText: "Deskripsi Singkat",
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _imageController,
                  decoration: const InputDecoration(
                    labelText: "URL Gambar (Link)",
                    hintText: "https://example.com/image.jpg",
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_titleController.text.isEmpty) return;

                final data = {
                  'title': _titleController.text,
                  'subtitle': _subtitleController.text,
                  'image': _imageController.text.isEmpty
                      ? 'https://via.placeholder.com/150' // Default image jika kosong
                      : _imageController.text,
                  'createdAt': FieldValue.serverTimestamp(),
                };

                try {
                  if (docId == null) {
                    // Create (Tambah Baru)
                    await FirebaseFirestore.instance
                        .collection('news')
                        .add(data);
                  } else {
                    // Update (Edit Existing)
                    await FirebaseFirestore.instance
                        .collection('news')
                        .doc(docId)
                        .update(data);
                  }
                  if (mounted) Navigator.pop(context);
                  _clearControllers();
                } catch (e) {
                  debugPrint("Error: $e");
                }
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  // Fungsi Delete Data
  Future<void> _deleteNews(String docId) async {
    await FirebaseFirestore.instance.collection('news').doc(docId).delete();
  }

  // Helper untuk membersihkan form
  void _clearControllers() {
    _titleController.clear();
    _subtitleController.clear();
    _imageController.clear();
  }

  // Helper untuk mengisi form saat Edit ditekan
  void _populateControllers(Map<String, dynamic> data) {
    _titleController.text = data['title'] ?? '';
    _subtitleController.text = data['subtitle'] ?? '';
    _imageController.text = data['image'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Berita")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _clearControllers();
          _addOrUpdateNews(); // Mode Tambah
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // READ DATA dari Firestore secara Realtime
        stream: FirebaseFirestore.instance
            .collection('news')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada berita."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;
              String docId = doc.id;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(data['image'] ?? ''),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) =>
                            const Icon(Icons.error),
                      ),
                    ),
                  ),
                  title: Text(
                    data['title'] ?? 'Tanpa Judul',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    data['subtitle'] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Edit
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          _populateControllers(data);
                          _addOrUpdateNews(docId: docId); // Mode Edit
                        },
                      ),
                      // Tombol Hapus
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Hapus Berita?"),
                              content: const Text(
                                "Data yang dihapus tidak bisa dikembalikan.",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text("Batal"),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () {
                                    _deleteNews(docId);
                                    Navigator.pop(ctx);
                                  },
                                  child: const Text(
                                    "Hapus",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

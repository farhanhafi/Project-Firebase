import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'profile_page.dart';
import 'news_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Data Dummy Diperbanyak (Total 10 Berita)
  final List<Map<String, String>> _newsData = const [
    {
      "title": "Terobosan Baru AI di Dunia Medis",
      "subtitle":
          "Kecerdasan buatan kini mampu mendeteksi penyakit lebih dini...",
      "description":
          "Dunia medis kembali digemparkan dengan penemuan terbaru di bidang kecerdasan buatan (AI). Sebuah sistem AI baru yang dikembangkan oleh para peneliti di Universitas Teknologi ternama kini mampu mendeteksi tanda-tanda awal penyakit kronis seperti kanker dan diabetes dengan akurasi mencapai 98%.\n\nSistem ini bekerja dengan menganalisis ribuan data rekam medis dan hasil pemindaian dalam hitungan detik. Hal ini diharapkan dapat membantu dokter dalam memberikan diagnosis yang lebih cepat dan akurat, sehingga penanganan pasien dapat dilakukan sedini mungkin.",
      "image":
          "https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?auto=format&fit=crop&w=500&q=60",
    },
    {
      "title": "Pasar Saham Global Menghijau",
      "subtitle":
          "Indeks saham gabungan mengalami kenaikan signifikan hari ini...",
      "description":
          "Pasar saham global hari ini ditutup dengan sentimen positif yang kuat. Indeks saham gabungan di berbagai bursa utama dunia, termasuk Wall Street dan Bursa Efek Asia, mencatatkan kenaikan signifikan.\n\nKenaikan ini didorong oleh laporan keuangan perusahaan teknologi yang melampaui ekspektasi serta meredanya kekhawatiran mengenai inflasi global. Para investor tampak optimis menyambut kebijakan ekonomi baru yang diterapkan oleh bank sentral.",
      "image":
          "https://images.unsplash.com/photo-1621264448270-9ef00e88a935?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nnx8U0FIQU18ZW58MHx8MHx8fDA%3D",
    },
    {
      "title": "Peluncuran Roket Luar Angkasa",
      "subtitle": "Misi terbaru ke Mars resmi diluncurkan pagi ini...",
      "description":
          "Badan antariksa internasional sukses meluncurkan roket terbarunya pagi ini dalam misi eksplorasi Mars. Roket yang membawa robot penjelajah canggih ini dijadwalkan akan mendarat di planet merah tersebut dalam waktu enam bulan ke depan.\n\nMisi ini bertujuan untuk mencari tanda-tanda kehidupan purba serta mengumpulkan sampel batuan yang nantinya akan dibawa kembali ke Bumi untuk diteliti lebih lanjut.",
      "image":
          "https://images.unsplash.com/photo-1517976487492-5750f3195933?auto=format&fit=crop&w=500&q=60",
    },
    {
      "title": "Wisata Alam Terbaik 2024",
      "subtitle": "Daftar destinasi wisata yang wajib dikunjungi tahun ini...",
      "description":
          "Menyambut musim liburan tahun 2024, majalah travel dunia merilis daftar destinasi wisata alam terbaik yang wajib dikunjungi. Di urutan pertama terdapat Raja Ampat, Indonesia, yang terkenal dengan keindahan bawah lautnya yang memukau.\n\nSelain itu, destinasi pegunungan di Swiss dan pantai tersembunyi di Yunani juga masuk dalam daftar rekomendasi bagi para pelancong yang mencari ketenangan dan keindahan alam.",
      "image":
          "https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?auto=format&fit=crop&w=500&q=60",
    },
    {
      "title": "Revolusi Mobil Listrik",
      "subtitle":
          "Produsen otomotif berlomba menciptakan baterai tahan lama...",
      "description":
          "Industri otomotif sedang mengalami transformasi besar-besaran menuju era kendaraan listrik. Berbagai produsen mobil terkemuka kini berlomba-lomba mengembangkan teknologi baterai solid-state yang diklaim lebih tahan lama dan lebih cepat dalam pengisian daya.\n\nRevolusi ini diharapkan dapat mempercepat adopsi kendaraan ramah lingkungan secara global dan mengurangi ketergantungan pada bahan bakar fosil.",
      "image":
          "https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=500&q=60",
    },
    // --- DATA BARU ---
    {
      "title": "Timnas Garuda Menang Telak",
      "subtitle":
          "Pertandingan sengit berakhir dengan kemenangan manis bagi timnas...",
      "description":
          "Stadion Gelora Bung Karno bergemuruh tadi malam setelah Timnas Indonesia berhasil mengalahkan lawannya dengan skor telak 3-0 dalam laga persahabatan internasional. Gol-gol indah tercipta melalui kerjasama tim yang solid dan strategi pelatih yang jitu.\n\nKemenangan ini menjadi modal penting bagi skuad Garuda untuk menghadapi turnamen Piala Asia mendatang. Suporter berharap tren positif ini dapat terus dipertahankan.",
      "image":
          "https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=500&q=60",
    },
    {
      "title": "Festival Kuliner Nusantara",
      "subtitle":
          "Ribuan pengunjung memadati festival makanan terbesar tahun ini...",
      "description":
          "Festival Kuliner Nusantara kembali digelar di Jakarta Convention Center. Acara tahunan ini menghadirkan lebih dari 500 stan makanan yang menyajikan cita rasa otentik dari Sabang sampai Merauke.\n\nPengunjung dapat mencicipi berbagai hidangan legendaris seperti Rendang Padang, Soto Betawi, hingga Papeda Papua. Acara ini bertujuan untuk melestarikan warisan kuliner Indonesia dan memperkenalkannya kepada dunia.",
      "image":
          "https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=500&q=60",
    },
    {
      "title": "Tips Menjaga Kesehatan Mental",
      "subtitle":
          "Pentingnya keseimbangan hidup di era digital yang serba cepat...",
      "description":
          "Kesehatan mental menjadi isu yang semakin diperhatikan di era modern ini. Tekanan pekerjaan dan paparan media sosial yang berlebihan seringkali memicu stres dan kecemasan.\n\nPara ahli menyarankan untuk rutin melakukan detoks digital, berolahraga, dan meditasi. Meluangkan waktu untuk hobi dan berinteraksi sosial secara langsung juga sangat penting untuk menjaga keseimbangan emosional.",
      "image":
          "https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&w=500&q=60",
    },
    {
      "title": "Bitcoin Tembus Rekor Baru",
      "subtitle": "Mata uang kripto kembali menjadi sorotan investor global...",
      "description":
          "Bitcoin kembali mencatatkan sejarah dengan menembus harga tertinggi sepanjang masa. Lonjakan ini dipicu oleh adopsi institusional yang semakin luas dan ketidakpastian ekonomi global.\n\nBanyak analis memprediksi bahwa aset kripto akan semakin mainstream di masa depan, meskipun volatilitas pasar tetap menjadi risiko yang perlu diwaspadai oleh para investor pemula.",
      "image":
          "https://images.unsplash.com/photo-1518546305927-5a555bb7020d?auto=format&fit=crop&w=500&q=60",
    },
    {
      "title": "Pemanasan Global Mengkhawatirkan",
      "subtitle": "Data terbaru menunjukkan kenaikan suhu bumi yang drastis...",
      "description":
          "Laporan terbaru dari panel iklim PBB menunjukkan bahwa suhu rata-rata bumi telah meningkat lebih cepat dari prediksi sebelumnya. Es di kutub mencair dengan kecepatan yang mengkhawatirkan, menyebabkan naiknya permukaan air laut.\n\nPara pemimpin dunia didesak untuk segera mengambil tindakan nyata dalam mengurangi emisi karbon dan beralih ke energi terbarukan sebelum kerusakan lingkungan menjadi permanen.",
      "image":
          "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=500&q=60",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // === HEADER AREA ===
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              String name = "User";
              if (snapshot.hasData && snapshot.data!.data() != null) {
                var data = snapshot.data!.data() as Map<String, dynamic>;
                name = data['name'] ?? "User";
              }

              return Container(
                padding: const EdgeInsets.only(
                  top: 50,
                  left: 24,
                  right: 24,
                  bottom: 35,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade800,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.shade900.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Navbar Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white70,
                            ),
                            children: [
                              TextSpan(text: "Portal"),
                              TextSpan(
                                text: "Berita.",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ProfilePage(),
                                  ),
                                );
                              },
                              child: const CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.white,
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundImage: NetworkImage(
                                    "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=100&q=60",
                                  ),
                                  child: Icon(
                                    Icons.person,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => AuthService().signOut(),
                              child: const Icon(
                                Icons.logout,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 35),

                    // Greeting Section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Selamat Datang Kembali,",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue.shade100,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -1.0,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: 60,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.trending_up,
                                color: Colors.white70,
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Berita terhangat hari ini",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          // === KONTEN LIST BERITA ===
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              children: [
                const Text(
                  "Rekomendasi Untukmu",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                ..._newsData.map((news) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          // FIX: Kirim 'newsId' menggunakan judul berita agar fitur komentar berfungsi
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NewsDetailPage(
                                news: news,
                                newsId:
                                    news['title']!, // Menggunakan judul sebagai ID
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            // Widget Hero
                            Hero(
                              tag: news['image']!,
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(20),
                                  bottomLeft: Radius.circular(20),
                                ),
                                child: Image.network(
                                  news['image']!,
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, _, __) => Container(
                                    width: 110,
                                    height: 110,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.broken_image),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.shade50,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        "HOT NEWS",
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange.shade800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      news['title']!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      news['subtitle']!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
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
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

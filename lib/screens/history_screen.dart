import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final Color yaleBlue = const Color(0xFF173B64);
  final Color aliceBlue = const Color(0xFFF6FAFF);
  final Color naplesYellow = const Color(0xFFFFDE70);

  String _activeTab = 'Minggu';
  final List<String> _tabs = ['Hari', 'Minggu', 'Bulan', 'Tahun'];

  void _showDetail(Map<String, dynamic> data) {
    bool isMasuk = data['type'] == 'masuk';
    DateTime date = (data['date'] as Timestamp).toDate();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Center(
          child: Text(
            "Detail Transaksi",
            style: TextStyle(color: yaleBlue, fontWeight: FontWeight.bold),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "${isMasuk ? '+' : '-'} Rp ${data['amount']}",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isMasuk ? Colors.green : Colors.red,
                ),
              ),
            ),
            const Divider(height: 30),
            _detailRow("Jenis Transaksi", data['category'] ?? 'Lainnya'),
            _detailRow("Keterangan", data['title']),
            _detailRow("Tanggal", "${date.day}/${date.month}/${date.year}"),
            _detailRow(
              "Jam",
              "${date.hour}:${date.minute.toString().padLeft(2, '0')}",
            ),
            if (data['targetUser'] != null)
              _detailRow("Penerima", data['targetUser']),
            _detailRow("Status", "Berhasil", color: Colors.green),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: yaleBlue),
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String title, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: aliceBlue,
      appBar: AppBar(
        title: const Text("Grafik & Riwayat"),
        backgroundColor: yaleBlue,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: yaleBlue,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _tabs
                  .map(
                    (tab) => GestureDetector(
                      onTap: () => setState(() => _activeTab = tab),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _activeTab == tab
                              ? naplesYellow
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tab,
                          style: TextStyle(
                            color: _activeTab == tab
                                ? yaleBlue
                                : Colors.white70,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          Container(
            width: double.infinity,
            height: 150,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildBar(40),
                _buildBar(70),
                _buildBar(100, isMax: true),
                _buildBar(50),
                _buildBar(80),
                _buildBar(30),
                _buildBar(60),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Semua Riwayat",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('transactions')
                  .where(
                    'userId',
                    isEqualTo: FirebaseAuth.instance.currentUser?.uid,
                  )
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Text("Error: ${snapshot.error}");
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                  return const Center(child: Text("Belum ada transaksi"));

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final data =
                        snapshot.data!.docs[index].data()
                            as Map<String, dynamic>;
                    bool isMasuk = data['type'] == 'masuk';
                    return GestureDetector(
                      onTap: () => _showDetail(data),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isMasuk
                                  ? Icons.arrow_circle_down
                                  : Icons.arrow_circle_up,
                              color: isMasuk ? Colors.green : Colors.red,
                              size: 30,
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['title'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    data['category'] ?? '-',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "${isMasuk ? '+' : '-'} Rp${data['amount']}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isMasuk ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double height, {bool isMax = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isMax)
          const Text("Max", style: TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 5),
        Container(
          width: 15,
          height: height,
          decoration: BoxDecoration(
            color: isMax ? naplesYellow : yaleBlue.withOpacity(0.3),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }
}

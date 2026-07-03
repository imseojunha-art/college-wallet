import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final Color yaleBlue = const Color(0xFF173B64);
  String _filter = 'Bulan';
  void _showTransactionDetail(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) {
        DateTime date = (data['date'] as Timestamp).toDate();
        String formattedDate = DateFormat(
          'EEEE, dd MMM yyyy - HH:mm',
        ).format(date);
        bool isMasuk = data['type'] == 'masuk';

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Detail Transaksi",
            style: TextStyle(color: yaleBlue, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Jenis: ${data['category']}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text("Deskripsi: ${data['title']}"),
              if (data['target'] != null && data['target'] != '')
                Text("Ke / Dari: ${data['target']}"),
              Text("Metode: ${data['method'] ?? '-'}"),
              const SizedBox(height: 10),
              Text("Waktu: $formattedDate"),
              const SizedBox(height: 20),
              Text(
                "${isMasuk ? 'Pemasukan' : 'Pengeluaran'}: Rp ${data['amount']}",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isMasuk ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Tutup", style: TextStyle(color: yaleBlue)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      appBar: AppBar(
        title: Text(
          "Rekap Data",
          style: TextStyle(color: yaleBlue, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: yaleBlue),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('transactions')
            .where('userId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          List<FlSpot> spots = [
            const FlSpot(1, 10),
            const FlSpot(2, 50),
            const FlSpot(3, 30),
            const FlSpot(4, 80),
          ];

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['Hari', 'Minggu', 'Bulan', 'Tahun'].map((e) {
                    return ChoiceChip(
                      label: Text(e),
                      selected: _filter == e,
                      onSelected: (val) => setState(() => _filter = e),
                      selectedColor: const Color(0xFFFFDE70),
                    );
                  }).toList(),
                ),
              ),

              Container(
                height: 200,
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
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: yaleBlue,
                        barWidth: 4,
                        isStrokeCapRound: true,
                        belowBarData: BarAreaData(
                          show: true,
                          color: yaleBlue.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Riwayat Lengkap",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final data =
                        snapshot.data!.docs[index].data()
                            as Map<String, dynamic>;
                    bool isMasuk = data['type'] == 'masuk';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        onTap: () => _showTransactionDetail(data),
                        leading: Icon(
                          isMasuk ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isMasuk ? Colors.green : Colors.red,
                        ),
                        title: Text(
                          data['title'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          DateFormat(
                            'dd MMM yyyy',
                          ).format((data['date'] as Timestamp).toDate()),
                        ),
                        trailing: Text(
                          "Rp ${data['amount']}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isMasuk ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

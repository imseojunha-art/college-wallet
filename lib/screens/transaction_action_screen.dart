import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TransactionActionScreen extends StatefulWidget {
  final String actionType;

  const TransactionActionScreen({super.key, required this.actionType});

  @override
  State<TransactionActionScreen> createState() =>
      _TransactionActionScreenState();
}

class _TransactionActionScreenState extends State<TransactionActionScreen> {
  final _amountController = TextEditingController();
  final _targetController = TextEditingController();
  String _selectedMethod = 'E-Wallet';
  final List<String> _methods = ['E-Wallet', 'Indomaret', 'M-Banking'];
  final List<int> _presets = [10000, 20000, 50000, 100000, 200000, 500000];

  void _setPreset(int amount) {
    setState(() {
      _amountController.text = amount.toString();
    });
  }

  Future<void> _processTransaction() async {
    int amount = int.tryParse(_amountController.text.replaceAll('.', '')) ?? 0;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Masukkan nominal yang valid")),
      );
      return;
    }
    if (amount > 2000000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Limit transaksi maksimal Rp 2.000.000")),
      );
      return;
    }
    if (widget.actionType == 'Transfer' && _targetController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Masukkan ID/NIM Penerima COLLET")),
      );
      return;
    }

    String dbType = (widget.actionType == 'Top Up') ? 'masuk' : 'keluar';
    String title = "${widget.actionType} via $_selectedMethod";
    if (widget.actionType == 'Transfer') {
      title = "Transfer ke ${_targetController.text}";
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('transactions').add({
        'userId': user?.uid,
        'title': title,
        'amount': amount,
        'type': dbType,
        'date': Timestamp.now(),
        'category': widget.actionType,
        'method': _selectedMethod,
        'target': _targetController.text,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${widget.actionType} Berhasil!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      appBar: AppBar(
        title: Text(
          widget.actionType,
          style: const TextStyle(
            color: Color(0xFF173B64),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF173B64)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Pilih Metode",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B64),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _selectedMethod,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              items: _methods
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedMethod = val!),
            ),
            const SizedBox(height: 20),

            if (widget.actionType == 'Transfer') ...[
              const Text(
                "NIM / ID Penerima (Sesama COLLET)",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B64),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _targetController,
                decoration: InputDecoration(
                  hintText: "Contoh: 2410917...",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            const Text(
              "Nominal",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B64),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: "Rp ",
                hintText: "0",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text(
                "Maksimal Rp 2.000.000 / transaksi",
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
            const SizedBox(height: 20),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _presets.map((amount) {
                return OutlinedButton(
                  onPressed: () => _setPreset(amount),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    foregroundColor: const Color(0xFF173B64),
                  ),
                  child: Text("Rp ${amount ~/ 1000}k"),
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _processTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF173B64),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  "Konfirmasi ${widget.actionType}",
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

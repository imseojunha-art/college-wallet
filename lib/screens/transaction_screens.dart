import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TopUpWithdrawScreen extends StatefulWidget {
  final bool isWithdraw;
  const TopUpWithdrawScreen({super.key, required this.isWithdraw});

  @override
  State<TopUpWithdrawScreen> createState() => _TopUpWithdrawScreenState();
}

class _TopUpWithdrawScreenState extends State<TopUpWithdrawScreen> {
  final TextEditingController _amountController = TextEditingController();
  String _selectedMethod = 'E-Wallet';
  final List<String> _methods = ['E-Wallet', 'Indomaret', 'M-Banking'];
  final List<int> _presets = [10000, 20000, 50000, 100000, 200000, 500000];

  final Color yaleBlue = const Color(0xFF173B64);
  final Color aliceBlue = const Color(0xFFF6FAFF);

  void _submit() async {
    if (_amountController.text.isEmpty) return;
    int amount = int.parse(
      _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    if (amount > 2000000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Limit maksimal sekali transaksi adalah Rp 2.000.000"),
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('transactions').add({
        'userId': FirebaseAuth.instance.currentUser?.uid,
        'amount': amount,
        'type': widget.isWithdraw ? 'keluar' : 'masuk',
        'title': widget.isWithdraw
            ? 'Withdraw ke $_selectedMethod'
            : 'Top Up via $_selectedMethod',
        'category': widget.isWithdraw ? 'Withdraw' : 'Top Up',
        'date': Timestamp.now(),
      });
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${widget.isWithdraw ? 'Withdraw' : 'Top Up'} Berhasil!",
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: aliceBlue,
      appBar: AppBar(
        title: Text(widget.isWithdraw ? "Withdraw" : "Top Up"),
        backgroundColor: yaleBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            const Text(
              "Pilih Nominal Cepat",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _presets
                  .map(
                    (preset) => ActionChip(
                      label: Text("Rp $preset"),
                      onPressed: () => setState(
                        () => _amountController.text = preset.toString(),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Atau ketik nominal",
                border: OutlineInputBorder(),
                prefixText: "Rp ",
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "*Limit maksimal Rp 2.000.000 / transaksi",
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
            const SizedBox(height: 30),
            DropdownButtonFormField<String>(
              value: _selectedMethod,
              decoration: const InputDecoration(
                labelText: "Metode Pembayaran",
                border: OutlineInputBorder(),
              ),
              items: _methods
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedMethod = val!),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: yaleBlue,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _submit,
              child: const Text(
                "Konfirmasi Transaksi",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();

  final Color yaleBlue = const Color(0xFF173B64);
  final Color aliceBlue = const Color(0xFFF6FAFF);

  void _submit() async {
    if (_amountController.text.isEmpty || _targetController.text.isEmpty)
      return;
    int amount = int.parse(
      _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    try {
      await FirebaseFirestore.instance.collection('transactions').add({
        'userId': FirebaseAuth.instance.currentUser?.uid,
        'amount': amount,
        'type': 'keluar',
        'title': 'Transfer ke ${_targetController.text}',
        'category': 'Transfer',
        'targetUser': _targetController.text,
        'date': Timestamp.now(),
      });
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Transfer Berhasil!")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: aliceBlue,
      appBar: AppBar(
        title: const Text("Transfer Sesama COLLET"),
        backgroundColor: yaleBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                "Transfer hanya berlaku untuk sesama pengguna COLLET (Gunakan NIM atau Username).",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _targetController,
              decoration: const InputDecoration(
                labelText: "NIM / Username Penerima",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nominal Transfer",
                border: OutlineInputBorder(),
                prefixText: "Rp ",
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: yaleBlue,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _submit,
              child: const Text(
                "Kirim Sekarang",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

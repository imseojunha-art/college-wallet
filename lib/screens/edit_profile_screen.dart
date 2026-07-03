import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _alamatController = TextEditingController();
  final _teleponController = TextEditingController();
  final _dobController = TextEditingController();
  String? _selectedFakultas;

  final List<String> _fakultasList = [
    'Fakultas Teknik',
    'Fakultas Ekonomi',
    'Fakultas Ilmu Komputer',
    'Fakultas Hukum',
  ];

  @override
  void initState() {
    super.initState();
    _namaController.text = widget.userData['nama'] ?? '';
    _nimController.text = widget.userData['nim'] ?? '';
    _alamatController.text = widget.userData['alamat'] ?? '';
    _teleponController.text = widget.userData['telepon'] ?? '';
    _dobController.text = widget.userData['dob'] ?? '';
    _selectedFakultas = widget.userData['fakultas'] != '-'
        ? widget.userData['fakultas']
        : null;
  }

  Future<void> _updateProfile() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'nama': _namaController.text,
        'nim': _nimController.text,
        'alamat': _alamatController.text,
        'telepon': _teleponController.text,
        'dob': _dobController.text,
        'fakultas': _selectedFakultas,
      }, SetOptions(merge: true));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profil")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _namaController,
            decoration: const InputDecoration(labelText: "Nama"),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nimController,
            decoration: const InputDecoration(labelText: "NIM"),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _dobController,
            decoration: const InputDecoration(labelText: "Tanggal Lahir"),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _alamatController,
            decoration: const InputDecoration(labelText: "Alamat"),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _teleponController,
            decoration: const InputDecoration(labelText: "No Telepon"),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _selectedFakultas,
            decoration: const InputDecoration(labelText: "Fakultas/Prodi"),
            items: _fakultasList
                .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                .toList(),
            onChanged: (v) => setState(() => _selectedFakultas = v),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _updateProfile,
            child: const Text("Simpan Perubahan"),
          ),
        ],
      ),
    );
  }
}

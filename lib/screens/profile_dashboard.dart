import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'edit_profile_screen.dart';

class ProfileDashboard extends StatelessWidget {
  const ProfileDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final Map<String, dynamic> data =
            (snapshot.hasData && snapshot.data!.exists)
            ? snapshot.data!.data() as Map<String, dynamic>
            : {
                'nama': 'Belum diisi',
                'dob': '-',
                'nim': '-',
                'alamat': '-',
                'telepon': '-',
                'fakultas': '-',
              };

        return Scaffold(
          appBar: AppBar(
            title: const Text("Dashboard Mahasiswa"),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => FirebaseAuth.instance.signOut(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(userData: data),
                ),
              );
            },
            child: const Icon(Icons.edit),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 50,
                  child: Icon(Icons.person, size: 50),
                ),
              ),
              const SizedBox(height: 20),

              _buildTile("Nama", data['nama'] ?? "Belum diisi"),
              _buildTile("Tanggal Lahir", data['dob'] ?? "-"),
              _buildTile("NIM", data['nim'] ?? "-"),
              _buildTile("Alamat", data['alamat'] ?? "-"),
              _buildTile("No Telepon", data['telepon'] ?? "-"),
              _buildTile("Fakultas/Prodi", data['fakultas'] ?? "-"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTile(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../util/todo_form_helper.dart';
import 'item_card.dart';

/// Halaman daftar To-Do (Read). Data dibaca real-time dari koleksi `todo`.
class DataMhs extends StatefulWidget {
  const DataMhs({super.key});

  @override
  State<DataMhs> createState() => _DataMhs();
}

class _DataMhs extends State<DataMhs> {
  @override
  Widget build(BuildContext context) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference mahasiswa = firestore.collection('todo');

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamed(context, 'home_screen');
          },
        ),
        actions: [
          // Tombol + di AppBar -> ke halaman Add To-Do
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, 'add_todo'),
          ),
        ],
        title: const Text('To-Do-List', style: TextStyle(color: Colors.white)),
        backgroundColor: kTodoPurple,
      ),
      // Tombol + melayang di pojok kanan bawah
      floatingActionButton: FloatingActionButton(
        backgroundColor: kTodoPurple,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.pushNamed(context, 'add_todo'),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: mahasiswa.snapshots(),
        builder: (_, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada data. Tekan + untuk menambah.'));
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: docs.map<Widget>((e) {
              final d = e.data() as Map<String, dynamic>;
              return ItemCard(
                '${d['desc_task'] ?? 'N/A'}',
                '${d['date_create'] ?? 'N/A'}',
                '${d['due_date'] ?? 'N/A'}',
                '${d['priority'] ?? 'N/A'}',
                e.id,
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

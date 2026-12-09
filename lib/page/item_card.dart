import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ItemCard extends StatelessWidget {
  final String desc_task;
  final String date_create;
  final String due_date;
  final String priority;
  final String documentId;

  const ItemCard(
    this.desc_task,
    this.date_create,
    this.due_date,
    this.priority,
    this.documentId, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference mahasiswa = firestore.collection('todo');

    // Menggunakan MediaQuery untuk responsivitas ukuran
    double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF6F35A5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Kolom kiri untuk menampilkan deskripsi dan informasi tugas
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Membatasi panjang teks dengan media query agar tidak terlalu panjang
                SizedBox(
                  width: screenWidth * 0.5,
                  child: Text(
                    desc_task,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow
                        .ellipsis, // Untuk menghindari teks yang terlalu panjang
                    maxLines: 2, // Membatasi jumlah baris teks
                  ),
                ),
                Text(
                  "Date Create: $date_create",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Due Date: $due_date",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Priority: $priority",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          // Row untuk tombol Edit dan Delete, agar tombol berada di samping
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Tombol Edit
              SizedBox(
                height: 40,
                width: screenWidth * 0.2, // Tombol menyesuaikan dengan ukuran layar
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6F35A5), // Warna ungu
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(8), // Sudut tombol melengkung
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.edit,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, 'update_todo', arguments: {
                      'desc_task': desc_task,
                      'date_create': date_create,
                      'due_date': due_date,
                      'priority': priority,
                      'documentId': documentId,
                    });
                  },
                ),
              ),
              const SizedBox(width: 10), // Jarak antar tombol
              // Tombol Delete
              SizedBox(
                height: 40,
                width: screenWidth * 0.2, // Tombol menyesuaikan dengan ukuran layar
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6F35A5), // Warna ungu
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(8), // Sudut tombol melengkung
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: const Text("Warning"),
                          content: const Text("Remove this data?"),
                          actions: <Widget>[
                            TextButton(
                              child: const Text('CANCEL'),
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                              },
                            ),
                            TextButton(
                              child: const Text('REMOVE'),
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                Navigator.of(dialogContext).pop();
                                try {
                                  await mahasiswa.doc(documentId).delete();
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text('To-Do berhasil dihapus dari Firebase!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                } catch (e) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Gagal menghapus: $e'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

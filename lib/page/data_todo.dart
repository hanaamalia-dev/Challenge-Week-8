import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'item_card.dart';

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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamed(context, 'home_screen');
          },
        ),
        title: const Text('To-Do-List'),
        backgroundColor: const Color(0xFF6F35A5),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ListView(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  children: [
                    StreamBuilder<QuerySnapshot>(
                      stream: mahasiswa.snapshots(),
                      builder: (_, snapshot) {
                        if (snapshot.hasError) {
                          return Text('Error: ${snapshot.error}');
                        }
                        if (snapshot.hasData) {
                          return Column(
                            children: snapshot.data!.docs.map<Widget>((e) {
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
                        } else {
                          return const Text('Loading');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

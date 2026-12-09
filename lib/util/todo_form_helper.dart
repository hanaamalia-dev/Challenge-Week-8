import 'package:flutter/material.dart';

/// Warna utama aplikasi (ungu), dipakai di semua halaman To-Do.
const Color kTodoPurple = Color(0xFF6F35A5);

/// Mengubah [DateTime] menjadi teks `yyyy-MM-dd` (contoh: 2026-12-09).
String formatDate(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

/// Mengubah teks `yyyy-MM-dd` menjadi [DateTime]. Mengembalikan null kalau gagal.
DateTime? parseDate(String text) => DateTime.tryParse(text);

/// Gaya kolom input yang dipakai bersama oleh halaman Add dan Update.
InputDecoration todoFieldDecoration({
  required String label,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: kTodoPurple),
    filled: true,
    fillColor: const Color(0xFFF6DBFA),
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: kTodoPurple, width: 1.5),
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    focusedBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: kTodoPurple, width: 2),
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  );
}

/// Membuka kalender dan mengembalikan tanggal yang dipilih (null jika dibatalkan).
Future<DateTime?> pickDate(BuildContext context, DateTime initial) {
  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
}

/// Pilihan prioritas yang tersedia di dropdown.
const List<String> kPriorities = ['High', 'Medium', 'Low'];

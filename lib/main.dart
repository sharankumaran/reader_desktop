import 'package:flutter/material.dart';
import 'package:reader_desktop/reader_screen.dart';

void main() {
  runApp(const ReaderApp());
}

class ReaderApp extends StatelessWidget {
  const ReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ReaderHome(),
    );
  }
}

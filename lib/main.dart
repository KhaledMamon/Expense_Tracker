import 'package:flutter/material.dart';
import 'splash.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'expense',
      home: Splash(),
    ),
  );
}

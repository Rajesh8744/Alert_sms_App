import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final AppTheme = ThemeData(
  primarySwatch: Colors.deepOrange,
  colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.deepOrange).copyWith(secondary: Colors.amber),
  textTheme: GoogleFonts.interTextTheme(),
  scaffoldBackgroundColor: Colors.grey[50],
  appBarTheme: AppBarTheme(elevation: 1, backgroundColor: Colors.white, foregroundColor: Colors.black),
  floatingActionButtonTheme: FloatingActionButtonThemeData(elevation: 6),
);

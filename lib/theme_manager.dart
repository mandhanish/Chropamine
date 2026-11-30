import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager {
  // Abu-abu gelap lembut (charcoal slate) yang nyaman di mata, bukan hitam pekat
  static const Color darkBg = Color(0xFF181A20);
  static const Color darkSurface = Color(0xFF242731);
  static const Color darkCardBorder = Color(0xFF323644);

  static final ValueNotifier<bool> isDarkMode = ValueNotifier<bool>(false);

  static Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('profile_dark_mode') ?? false;
  }

  static Future<void> toggleTheme() async {
    final nextValue = !isDarkMode.value;
    isDarkMode.value = nextValue;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('profile_dark_mode', nextValue);
  }
}
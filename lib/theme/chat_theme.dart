import 'package:flutter/material.dart';

/// WhatsApp-inspired palette and theme.
abstract final class ChatAppColors {
  static const headerGreen = Color(0xFF075E54);
  static const headerGreenLight = Color(0xFF128C7E);
  static const accentGreen = Color(0xFF25D366);
  static const chatWallpaper = Color(0xFFECE5DD);
  static const bubbleSent = Color(0xFFDCF8C6);
  static const bubbleReceived = Color(0xFFFFFFFF);
  static const tickDelivered = Color(0xFF667781);
  static const tickRead = Color(0xFF34B7F1);
  static const subtitleGrey = Color(0xFF667781);
  static const listDivider = Color(0xFFE0E0E0);
  static const unreadBadge = Color(0xFF25D366);
}

ThemeData buildChatAppTheme() {
  const seed = ChatAppColors.headerGreen;
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      primary: ChatAppColors.headerGreen,
      secondary: ChatAppColors.accentGreen,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: ChatAppColors.headerGreen,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    tabBarTheme: const TabBarThemeData(
      indicatorColor: Colors.white,
      labelColor: Colors.white,
      unselectedLabelColor: Color(0xAAFFFFFF),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ChatAppColors.accentGreen,
      foregroundColor: Colors.white,
      elevation: 6,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF323232),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
  );
}

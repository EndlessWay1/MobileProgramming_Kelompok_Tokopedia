import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:aplikasi_tokped/features/navigation/presentation/pages/navigation_menu.dart';
import 'package:aplikasi_tokped/features/coin/data/coin_controller.dart';
import 'package:aplikasi_tokped/features/cart/data/cart_controller.dart';
import 'package:aplikasi_tokped/features/favorite/data/favorite_controller.dart';
import 'package:aplikasi_tokped/features/profile/data/profile_photo_controller.dart';
import 'package:skeletonizer/skeletonizer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CoinController.instance.init();
  await CartController.instance.init();
  await FavoriteController.instance.init();
  await ProfilePhotoController.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Toko E-Commerce',
      builder: (context, child) => SkeletonizerConfig(
        data: const SkeletonizerConfigData(
          effect: ShimmerEffect(
            baseColor: Color(0xFFDDEBE4),
            highlightColor: Color(0xFFF1F8F4),
            duration: Duration(milliseconds: 1400),
          ),
          containersColor: Color(0xFFEAF4EF),
          justifyMultiLineText: true,
        ),
        child: child!,
      ),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          primary: AppColors.deepGreen,
          secondary: AppColors.primaryGreen,
          surface: AppColors.white,
        ),
        scaffoldBackgroundColor: AppColors.paleMint,
        textTheme: baseText.apply(
          bodyColor: AppColors.darkPine,
          displayColor: AppColors.darkPine,
        ),
        appBarTheme: AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.darkPine,
          titleTextStyle: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.darkPine,
            letterSpacing: -0.3,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.border,
          thickness: 1,
          space: 1,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.deepGreen,
            foregroundColor: AppColors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(14),
            ),
            textStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.deepGreen,
            side: const BorderSide(color: AppColors.border, width: 1.2),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.darkPine,
          contentTextStyle: GoogleFonts.plusJakartaSans(
            color: AppColors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const NavigationMenu(),
    );
  }
}

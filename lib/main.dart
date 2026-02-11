import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotel_ci/config/supabase.dart';
import 'package:hotel_ci/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await SupabaseConfig.init();
  } catch (e) {
    debugPrint('Supabase init skipped: $e');
  }

  runApp(
    const ProviderScope(
      child: HotelCIApp(),
    ),
  );
}

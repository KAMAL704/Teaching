import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final supabaseReady = await SupabaseService.initializeIfConfigured();
  runApp(ProviderScope(child: SmartCoachingApp(supabaseReady: supabaseReady)));
}

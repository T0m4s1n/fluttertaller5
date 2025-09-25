import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static String get supabaseUrl => dotenv.env['NEXT_PUBLIC_SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['NEXT_PUBLIC_SUPABASE_ANON_KEY'] ?? '';

  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }
}
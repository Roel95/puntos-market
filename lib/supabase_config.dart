import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  // Fallback values for development
  static const String _fallbackUrl = 'https://qcxwktqjsekxdcifroek.supabase.co';
  static const String _fallbackAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFjeHdrdHFqc2VreGRjaWZyb2VrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMxNzc3OTYsImV4cCI6MjA4ODc1Mzc5Nn0.Ztm5RpNM202ZHpN1iexxObqXsYeMTnRxFxPN3GO1_fI';
  static const String _fallbackAdminEmail = 'elangel561@gmail.com';

  static String get url {
    final envUrl = dotenv.env['SUPABASE_URL'] ?? '';
    return envUrl.isNotEmpty ? envUrl : _fallbackUrl;
  }

  static String get anonKey {
    final envKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
    return envKey.isNotEmpty ? envKey : _fallbackAnonKey;
  }

  static String get adminEmail {
    final envEmail = dotenv.env['ADMIN_EMAIL'] ?? '';
    return envEmail.isNotEmpty ? envEmail : _fallbackAdminEmail;
  }
}

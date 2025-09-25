import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DatabaseSetupService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Verifica si las tablas existen y están configuradas correctamente
  Future<bool> verifyDatabaseSetup() async {
    try {
      // Verificar tabla users
      await _client.from('users').select('id').limit(1);
      debugPrint('✅ Tabla users existe y es accesible');

      // Verificar tabla messages
      await _client.from('messages').select('id').limit(1);
      debugPrint('✅ Tabla messages existe y es accesible');

      return true;
    } catch (e) {
      debugPrint('❌ Error verificando la base de datos: $e');
      return false;
    }
  }


  /// Obtiene estadísticas de la base de datos
  Future<Map<String, int>> getDatabaseStats() async {
    try {
      final usersCount = await _client.from('users').select('id');
      final messagesCount = await _client.from('messages').select('id');

      return {
        'users': usersCount.length,
        'messages': messagesCount.length,
      };
    } catch (e) {
      debugPrint('❌ Error obteniendo estadísticas: $e');
      return {'users': 0, 'messages': 0};
    }
  }
}

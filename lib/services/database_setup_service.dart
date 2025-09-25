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

  /// Crea algunos usuarios de prueba si la tabla está vacía
  Future<void> createSampleUsers() async {
    try {
      final existingUsers = await _client.from('users').select('id').limit(1);
      
      if (existingUsers.isEmpty) {
        debugPrint('📝 Creando usuarios de prueba...');
        
        final sampleUsers = [
          {
            'email': 'juan.perez@ejemplo.com',
            'name': 'Juan',
            'last_name': 'Pérez',
            'phone': '+1234567890',
            'bio': 'Desarrollador Flutter apasionado',
            'status': 'active',
            'role': 'user',
          },
          {
            'email': 'maria.garcia@ejemplo.com',
            'name': 'María',
            'last_name': 'García',
            'phone': '+0987654321',
            'bio': 'Diseñadora UI/UX',
            'status': 'active',
            'role': 'user',
          },
          {
            'email': 'carlos.admin@ejemplo.com',
            'name': 'Carlos',
            'last_name': 'Admin',
            'phone': '+1122334455',
            'bio': 'Administrador del sistema',
            'status': 'active',
            'role': 'admin',
          },
        ];

        for (final user in sampleUsers) {
          await _client.from('users').insert(user);
        }
        
        debugPrint('✅ Usuarios de prueba creados exitosamente');
      } else {
        debugPrint('ℹ️ Ya existen usuarios en la base de datos');
      }
    } catch (e) {
      debugPrint('❌ Error creando usuarios de prueba: $e');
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

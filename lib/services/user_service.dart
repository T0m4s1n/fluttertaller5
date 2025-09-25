import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class UserService {
  final SupabaseClient _client = Supabase.instance.client;

  // Obtener todos los usuarios con filtros
  Future<List<UserModel>> getUsers({
    String? search,
    String? status,
    String? role,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      var query = _client.from('users').select('*');
      
      // Aplicar filtros
      if (search != null && search.isNotEmpty) {
        query = query.or('name.ilike.%$search%,last_name.ilike.%$search%,email.ilike.%$search%');
      }
      
      if (status != null) {
        query = query.eq('status', status);
      }
      
      if (role != null) {
        query = query.eq('role', role);
      }
      
      // Ordenar y paginar
      final finalQuery = query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await finalQuery;
      return (response as List)
          .map((json) => UserModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener usuarios: $e');
    }
  }

  // Obtener usuario por ID
  Future<UserModel?> getUserById(String id) async {
    try {
      final response = await _client
          .from('users')
          .select('*')
          .eq('id', id)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      if (e.toString().contains('PGRST116')) {
        return null; // Usuario no encontrado
      }
      throw Exception('Error al obtener usuario: $e');
    }
  }

  // Crear nuevo usuario
  Future<UserModel> createUser({
    required String email,
    required String name,
    String? lastName,
    String? phone,
    String? bio,
    DateTime? birthDate,
    String? gender,
    String? password,
  }) async {
    try {
      // Crear usuario en Supabase Auth
      final authResponse = await _client.auth.signUp(
        email: email,
        password: password ?? 'temp_password_123',
      );

      if (authResponse.user == null) {
        throw Exception('Error al crear usuario en autenticación');
      }

      // Crear perfil en la tabla users
      final userData = {
        'id': authResponse.user!.id,
        'email': email,
        'name': name,
        'last_name': lastName,
        'phone': phone,
        'bio': bio,
        'birth_date': birthDate?.toIso8601String().split('T')[0],
        'gender': gender,
        'status': 'active',
        'role': 'user',
        'email_verified': false,
        'phone_verified': false,
      };

      final response = await _client
          .from('users')
          .insert(userData)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al crear usuario: $e');
    }
  }

  // Actualizar usuario
  Future<UserModel> updateUser(String id, Map<String, dynamic> updates) async {
    try {
      final response = await _client
          .from('users')
          .update({
            ...updates,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al actualizar usuario: $e');
    }
  }

  // Subir foto de perfil
  Future<String> uploadProfilePhoto(String userId, List<int> imageBytes) async {
    try {
      final fileName = 'profile_$userId.jpg';
      final filePath = 'profiles/$fileName';

      await _client.storage
          .from('user-photos')
          .uploadBinary(filePath, Uint8List.fromList(imageBytes));

      final photoUrl = _client.storage
          .from('user-photos')
          .getPublicUrl(filePath);

      // Actualizar URL de foto en la base de datos
      await updateUser(userId, {'photo_url': photoUrl});

      return photoUrl;
    } catch (e) {
      throw Exception('Error al subir foto: $e');
    }
  }

  // Eliminar usuario (soft delete)
  Future<void> deleteUser(String id) async {
    try {
      await _client
          .from('users')
          .update({
            'status': 'inactive',
            'deleted_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar usuario: $e');
    }
  }

  // Eliminar usuario permanentemente
  Future<void> permanentlyDeleteUser(String id) async {
    try {
      // Eliminar foto de perfil si existe
      try {
        await _client.storage
            .from('user-photos')
            .remove(['profiles/profile_$id.jpg']);
      } catch (e) {
        // Ignorar error si no existe la foto
      }

      // Eliminar usuario de la tabla
      await _client
          .from('users')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar usuario permanentemente: $e');
    }
  }

  // Cambiar rol de usuario
  Future<UserModel> changeUserRole(String id, String newRole) async {
    try {
      final response = await _client
          .from('users')
          .update({
            'role': newRole,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al cambiar rol: $e');
    }
  }

  // Cambiar estado de usuario
  Future<UserModel> changeUserStatus(String id, String newStatus) async {
    try {
      final response = await _client
          .from('users')
          .update({
            'status': newStatus,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al cambiar estado: $e');
    }
  }

  // Obtener estadísticas de usuarios
  Future<Map<String, int>> getUserStats() async {
    try {
      final response = await _client
          .from('users')
          .select('status, role');

      final users = response as List;
      
      final stats = <String, int>{
        'total': users.length,
        'active': users.where((u) => u['status'] == 'active').length,
        'inactive': users.where((u) => u['status'] == 'inactive').length,
        'suspended': users.where((u) => u['status'] == 'suspended').length,
        'admins': users.where((u) => u['role'] == 'admin').length,
        'moderators': users.where((u) => u['role'] == 'moderator').length,
        'users': users.where((u) => u['role'] == 'user').length,
      };

      return stats;
    } catch (e) {
      throw Exception('Error al obtener estadísticas: $e');
    }
  }
}

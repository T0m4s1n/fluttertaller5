import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';

class MessageService {
  final SupabaseClient _client = Supabase.instance.client;

  // Enviar mensaje
  Future<MessageModel> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    String messageType = 'text',
    String? attachmentUrl,
    String? attachmentName,
    int? attachmentSize,
  }) async {
    try {
      final messageData = {
        'sender_id': senderId,
        'receiver_id': receiverId,
        'content': content,
        'message_type': messageType,
        'attachment_url': attachmentUrl,
        'attachment_name': attachmentName,
        'attachment_size': attachmentSize,
        'is_read': false,
      };

      final response = await _client
          .from('messages')
          .insert(messageData)
          .select()
          .single();

      return MessageModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al enviar mensaje: $e');
    }
  }

  // Obtener conversación entre dos usuarios
  Future<List<MessageModel>> getConversation({
    required String userId1,
    required String userId2,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _client
          .from('messages')
          .select('*')
          .or('and(sender_id.eq.$userId1,receiver_id.eq.$userId2),and(sender_id.eq.$userId2,receiver_id.eq.$userId1)')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final messages = (response as List)
          .map((json) => MessageModel.fromJson(json))
          .toList();

      // Ordenar por fecha ascendente para mostrar cronológicamente
      messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      return messages;
    } catch (e) {
      throw Exception('Error al obtener conversación: $e');
    }
  }

  // Marcar mensajes como leídos
  Future<void> markMessagesAsRead({
    required String senderId,
    required String receiverId,
  }) async {
    try {
      await _client
          .from('messages')
          .update({'is_read': true})
          .eq('sender_id', senderId)
          .eq('receiver_id', receiverId)
          .eq('is_read', false);
    } catch (e) {
      throw Exception('Error al marcar mensajes como leídos: $e');
    }
  }

  // Obtener lista de conversaciones para un usuario
  Future<List<Map<String, dynamic>>> getConversations(String userId) async {
    try {
      // Obtener las últimas conversaciones
      final response = await _client
          .from('messages')
          .select('''
            *,
            sender:sender_id(id, name, last_name, photo_url),
            receiver:receiver_id(id, name, last_name, photo_url)
          ''')
          .or('sender_id.eq.$userId,receiver_id.eq.$userId')
          .order('created_at', ascending: false);

      final messages = response as List;
      final conversations = <String, Map<String, dynamic>>{};

      for (final msg in messages) {
        final otherUserId = msg['sender_id'] == userId 
            ? msg['receiver_id'] 
            : msg['sender_id'];
        
        final otherUser = msg['sender_id'] == userId 
            ? msg['receiver'] 
            : msg['sender'];

        if (!conversations.containsKey(otherUserId)) {
          conversations[otherUserId] = {
            'user': otherUser,
            'last_message': msg,
            'unread_count': 0,
          };
        }

        // Contar mensajes no leídos
        if (msg['receiver_id'] == userId && !msg['is_read']) {
          conversations[otherUserId]!['unread_count']++;
        }
      }

      return conversations.values.toList();
    } catch (e) {
      throw Exception('Error al obtener conversaciones: $e');
    }
  }

  // Subir archivo adjunto
  Future<String> uploadAttachment(
    String fileName,
    List<int> fileBytes,
    String messageType,
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileExtension = fileName.split('.').last;
      final newFileName = '${messageType}_$timestamp.$fileExtension';
      final filePath = 'attachments/$newFileName';

      await _client.storage
          .from('message-attachments')
          .uploadBinary(filePath, Uint8List.fromList(fileBytes));

      return _client.storage
          .from('message-attachments')
          .getPublicUrl(filePath);
    } catch (e) {
      throw Exception('Error al subir archivo: $e');
    }
  }

  // Eliminar mensaje (soft delete)
  Future<void> deleteMessage(String messageId) async {
    try {
      await _client
          .from('messages')
          .update({
            'deleted_at': DateTime.now().toIso8601String(),
          })
          .eq('id', messageId);
    } catch (e) {
      throw Exception('Error al eliminar mensaje: $e');
    }
  }

  // Editar mensaje
  Future<MessageModel> editMessage(String messageId, String newContent) async {
    try {
      final response = await _client
          .from('messages')
          .update({
            'content': newContent,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', messageId)
          .select()
          .single();

      return MessageModel.fromJson(response);
    } catch (e) {
      throw Exception('Error al editar mensaje: $e');
    }
  }

  // Obtener estadísticas de mensajes
  Future<Map<String, int>> getMessageStats(String userId) async {
    try {
      final response = await _client
          .from('messages')
          .select('*')
          .or('sender_id.eq.$userId,receiver_id.eq.$userId');

      final messages = response as List;
      
      final stats = <String, int>{
        'total_sent': messages.where((m) => m['sender_id'] == userId).length,
        'total_received': messages.where((m) => m['receiver_id'] == userId).length,
        'unread': messages.where((m) => 
            m['receiver_id'] == userId && !m['is_read']).length,
        'text_messages': messages.where((m) => m['message_type'] == 'text').length,
        'image_messages': messages.where((m) => m['message_type'] == 'image').length,
        'file_messages': messages.where((m) => m['message_type'] == 'file').length,
      };

      return stats;
    } catch (e) {
      throw Exception('Error al obtener estadísticas de mensajes: $e');
    }
  }
}

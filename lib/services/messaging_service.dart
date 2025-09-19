import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message.dart';
import '../models/user.dart';

class MessagingService {
  static const String _conversationsKey = 'conversations';
  static const String _messagesKey = 'messages';

  Future<List<Conversation>> getConversations(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final prefs = await SharedPreferences.getInstance();
    final conversationsJson = prefs.getString(_conversationsKey);

    if (conversationsJson == null) {
      return _getMockConversations(userId);
    }

    final List<dynamic> conversationsList = jsonDecode(conversationsJson);
    final conversations = conversationsList
        .map((json) => Conversation.fromJson(json))
        .where((conv) => conv.participant1Id == userId || conv.participant2Id == userId)
        .toList();

    conversations.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return conversations;
  }

  Future<List<Message>> getMessages(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final prefs = await SharedPreferences.getInstance();
    final messagesJson = prefs.getString('${_messagesKey}_$conversationId');

    if (messagesJson == null) {
      return _getMockMessages(conversationId);
    }

    final List<dynamic> messagesList = jsonDecode(messagesJson);
    final messages = messagesList
        .map((json) => Message.fromJson(json))
        .toList();

    messages.sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return messages;
  }

  Future<Message> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationId: conversationId,
      senderId: senderId,
      senderName: senderName,
      receiverId: receiverId,
      receiverName: receiverName,
      content: content,
      type: type,
      sentAt: DateTime.now(),
    );

    // Save message
    await _saveMessage(message);

    // Update conversation
    await _updateConversation(conversationId, content);

    return message;
  }

  Future<String> createConversation({
    required String participant1Id,
    required String participant1Name,
    required String participant2Id,
    required String participant2Name,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    // Check if conversation already exists
    final conversations = await getConversations(participant1Id);
    final existingConversation = conversations.where((conv) =>
        (conv.participant1Id == participant1Id && conv.participant2Id == participant2Id) ||
        (conv.participant1Id == participant2Id && conv.participant2Id == participant1Id)
    ).firstOrNull;

    if (existingConversation != null) {
      return existingConversation.id;
    }

    // Create new conversation
    final conversationId = DateTime.now().millisecondsSinceEpoch.toString();
    final conversation = Conversation(
      id: conversationId,
      participant1Id: participant1Id,
      participant1Name: participant1Name,
      participant2Id: participant2Id,
      participant2Name: participant2Name,
      lastMessageAt: DateTime.now(),
    );

    await _saveConversation(conversation);
    return conversationId;
  }

  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final messages = await getMessages(conversationId);
    final updatedMessages = messages.map((message) {
      if (message.receiverId == userId && !message.isRead) {
        return message.copyWith(isRead: true);
      }
      return message;
    }).toList();

    await _saveMessages(conversationId, updatedMessages);
  }

  Future<void> _saveMessage(Message message) async {
    final messages = await getMessages(message.conversationId);
    messages.add(message);
    await _saveMessages(message.conversationId, messages);
  }

  Future<void> _saveMessages(String conversationId, List<Message> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString('${_messagesKey}_$conversationId', messagesJson);
  }

  Future<void> _saveConversation(Conversation conversation) async {
    final conversations = await _getAllConversations();
    conversations.removeWhere((c) => c.id == conversation.id);
    conversations.add(conversation);
    await _saveAllConversations(conversations);
  }

  Future<void> _updateConversation(String conversationId, String lastMessage) async {
    final conversations = await _getAllConversations();
    final index = conversations.indexWhere((c) => c.id == conversationId);

    if (index != -1) {
      final conversation = conversations[index];
      final updatedConversation = Conversation(
        id: conversation.id,
        participant1Id: conversation.participant1Id,
        participant1Name: conversation.participant1Name,
        participant2Id: conversation.participant2Id,
        participant2Name: conversation.participant2Name,
        lastMessage: lastMessage,
        lastMessageAt: DateTime.now(),
        unreadCount: conversation.unreadCount + 1,
        isActive: conversation.isActive,
      );

      conversations[index] = updatedConversation;
      await _saveAllConversations(conversations);
    }
  }

  Future<List<Conversation>> _getAllConversations() async {
    final prefs = await SharedPreferences.getInstance();
    final conversationsJson = prefs.getString(_conversationsKey);

    if (conversationsJson == null) {
      return [];
    }

    final List<dynamic> conversationsList = jsonDecode(conversationsJson);
    return conversationsList.map((json) => Conversation.fromJson(json)).toList();
  }

  Future<void> _saveAllConversations(List<Conversation> conversations) async {
    final prefs = await SharedPreferences.getInstance();
    final conversationsJson = jsonEncode(conversations.map((c) => c.toJson()).toList());
    await prefs.setString(_conversationsKey, conversationsJson);
  }

  // Mock data for demonstration
  List<Conversation> _getMockConversations(String userId) {
    return [
      Conversation(
        id: 'conv_1',
        participant1Id: userId,
        participant1Name: 'Usuario Demo',
        participant2Id: 'worker_1',
        participant2Name: 'Carlos Mendoza',
        lastMessage: 'Hola, estoy interesado en sus servicios de pintura',
        lastMessageAt: DateTime.now().subtract(const Duration(hours: 2)),
        unreadCount: 1,
      ),
      Conversation(
        id: 'conv_2',
        participant1Id: userId,
        participant1Name: 'Usuario Demo',
        participant2Id: 'worker_2',
        participant2Name: 'Ana García',
        lastMessage: 'Perfecto, nos vemos mañana a las 9 AM',
        lastMessageAt: DateTime.now().subtract(const Duration(days: 1)),
        unreadCount: 0,
      ),
    ];
  }

  List<Message> _getMockMessages(String conversationId) {
    if (conversationId == 'conv_1') {
      return [
        Message(
          id: 'msg_1',
          conversationId: conversationId,
          senderId: '1',
          senderName: 'Usuario Demo',
          receiverId: 'worker_1',
          receiverName: 'Carlos Mendoza',
          content: 'Hola Carlos, vi tu perfil y me interesa contratar tus servicios de pintura',
          sentAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        Message(
          id: 'msg_2',
          conversationId: conversationId,
          senderId: 'worker_1',
          senderName: 'Carlos Mendoza',
          receiverId: '1',
          receiverName: 'Usuario Demo',
          content: '¡Hola! Claro, estaré encantado de ayudarte. ¿Qué tipo de trabajo de pintura necesitas?',
          sentAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
        ),
        Message(
          id: 'msg_3',
          conversationId: conversationId,
          senderId: '1',
          senderName: 'Usuario Demo',
          receiverId: 'worker_1',
          receiverName: 'Carlos Mendoza',
          content: 'Necesito pintar una habitación de aproximadamente 20m². ¿Podrías darme un presupuesto?',
          sentAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ];
    }
    return [];
  }
}
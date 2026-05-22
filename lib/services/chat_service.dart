import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  static const String baseUrl =
      "http://localhost/school_management_system/api";

  static Future<Map<String, dynamic>> getChatUsers({
    required String role,
  }) async {
    final url = Uri.parse("$baseUrl/chat/get_chat_users.php?role=$role");

    final response = await http.get(url);

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getMessages({
    required String userId,
    required String receiverId,
  }) async {
    final url = Uri.parse(
      "$baseUrl/chat/get_messages.php?user_id=$userId&receiver_id=$receiverId",
    );

    final response = await http.get(url);

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    final url = Uri.parse("$baseUrl/chat/send_message.php");

    final response = await http.post(
      url,
      body: {
        "sender_id": senderId,
        "receiver_id": receiverId,
        "message": message,
      },
    );

    return jsonDecode(response.body);
  }
}
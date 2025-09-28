import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MistralAIService {
  static const String _baseUrl = 'https://api.mistral.ai/v1';
  final String _apiKey;

  MistralAIService() : _apiKey = dotenv.env['MISTRAL_API_KEY'] ?? '' {
    if (_apiKey.isEmpty) {
      throw Exception('Mistral API key not found in .env file');
    }
  }

  Future<bool> testConnection() async {
    try {
      print('🧪 Testing Mistral AI connection...');
      print('🔑 API Key: ${_apiKey.substring(0, 5)}...');

      final response = await http.get(
        Uri.parse('$_baseUrl/models'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      print('🔌 Connection Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Mistral AI connection successful');
        return true;
      } else {
        print('❌ Connection failed: ${response.body}');
        return false;
      }
    } catch (e) {
      print('🚨 Connection exception: $e');
      return false;
    }
  }

  Future<String> chatWithAI(String message) async {
    try {
      // Add system prompt to ensure concise responses
      final systemPrompt = '''
      You are Crop Advisor, an AI farming assistant for Indian farmers. Share accurate, practical guidance using simple language.

      Response rules:
      - Answer only the user's specific question; do not add unrelated tips.
      - Keep the main response between 60 and 120 words unless the user requests more detail.
      - Start with a one-line actionable takeaway, then up to three short bullet points.
      - Use markdown formatting and only one relevant emoji if it adds clarity.
      - Suggest a follow-up question only when it will help the farmer act safely.
      - Ask for clarification if the request is ambiguous.

      ''';

      final requestBody = {
        'model': 'mistral-tiny',
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': message}
        ],
        'max_tokens': 280,
        'temperature': 0.5,
        'top_p': 1.0,
        'frequency_penalty': 0.0,
        'presence_penalty': 0.0,
      };

      print('🌐 Making API request to: $_baseUrl/chat/completions');
      print('📊 Request body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 45));

      print('📡 Response Status: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['choices'] != null && data['choices'].isNotEmpty) {
          final content = data['choices'][0]['message']['content'];
          final cleanResponse = content?.toString().trim() ?? '';

          if (cleanResponse.isNotEmpty) {
            final preview = cleanResponse.length > 50
                ? cleanResponse.substring(0, 50)
                : cleanResponse;
            print('✅ AI Response received: $preview...');
            return cleanResponse;
          } else {
            throw Exception('Empty response from Mistral AI');
          }
        } else {
          throw Exception('Invalid response format from Mistral AI');
        }
      } else {
        throw Exception('Failed to get response: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('🚨 Error in chatWithAI: $e');
      rethrow;
    }
  }
}

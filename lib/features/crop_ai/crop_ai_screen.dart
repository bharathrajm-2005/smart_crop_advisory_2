import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:async';
import '../../core/utils/app_colors.dart';
import '../../core/services/mistral_ai_service.dart';
import '../../core/services/weather_service.dart';
import '../../widgets/chat_message.dart';

class CropAIScreen extends StatefulWidget {
  const CropAIScreen({super.key});

  @override
  State<CropAIScreen> createState() => _CropAIScreenState();
}

class _CropAIScreenState extends State<CropAIScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _isConnected = true;
  String? _connectionStatus;

  // Quick suggestion chips
  final List<String> _quickSuggestions = [
    'What crops should I plant this season?',
    'How to improve soil health?',
    'Best irrigation practices',
    'Organic fertilizer recommendations',
    'Pest prevention tips',
    'Weather impact on farming',
    'Crop rotation advice',
    'Harvest timing tips',
  ];

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
    _testConnection();
  }

  Future<void> _testConnection() async {
    try {
      setState(() {
        _isConnected = false;
        _connectionStatus = 'Connecting to Crop Advisor...';
      });
      
      final mistralAIService = MistralAIService();
      final isConnected = await mistralAIService.testConnection();
      
      setState(() {
        _isConnected = isConnected;
        _connectionStatus = isConnected 
            ? 'Connected to Crop Advisor ✅' 
            : 'Failed to connect to AI service';
      });
      
      if (!isConnected) {
        _showConnectionError();
      }
    } catch (e) {
      setState(() {
        _isConnected = false;
        _connectionStatus = 'Connection failed: ${e.toString()}';
      });
      _showConnectionError();
    }
  }

  void _showConnectionError() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Unable to connect to Crop Advisor. Some features may be limited.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.orange[800],
          duration: const Duration(seconds: 5),
        ),
      );
    });
  }

  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage(
        text: '🌱 Welcome to Crop Advisor! 🌱\n\n'
            'I\'m your AI farming assistant, here to help with:\n\n'
            '• Crop selection and management\n'
            '• Weather-based farming advice\n'
            '🚜 Best farming practices\n'
            '🐛 Pest and disease management\n'
            '🌱 Soil health and fertilization\n'
            '💡 General agricultural guidance\n\n'
            'You can ask me questions or tap one of the suggestions below. What would you like to know today?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> _sendMessage({String? predefinedMessage}) async {
    final message = predefinedMessage ?? _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(
          text: message,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isTyping = true;
      _connectionStatus = 'Crop Advisor is typing...';
    });

    _scrollToBottom();

    try {
      String response;
      final mistralAIService = Provider.of<MistralAIService>(context, listen: false);

      if (_isCropSpecificQuery(message)) {
        response = await _getCropAdviceWithWeather(message, mistralAIService);
      } else {
        response = await mistralAIService.chatWithAI(message);
      }

      setState(() {
        _messages.add(
          ChatMessage(
            text: response,
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
        _connectionStatus = 'Connected to Crop Advisor ✅';
        _isTyping = false;
      });
    } catch (e) {
      setState(() {
        String errorMessage;
        
        if (e.toString().contains('SocketException') || 
            e.toString().contains('No internet connection')) {
          errorMessage = '🌐 No internet connection detected.\n\nPlease check your network settings and try again.';
          _connectionStatus = 'No internet connection';
          _isConnected = false;
        } else if (e.toString().contains('TimeoutException') || 
                   e.toString().contains('timeout')) {
          errorMessage = '⏱️ Request timed out.\n\nThe AI service is taking too long to respond. Please try again.';
          _connectionStatus = 'Request timeout';
        } else if (e.toString().contains('Rate limit') || 
                   e.toString().contains('429')) {
          errorMessage = '🚦 Too many requests.\n\nI\'m receiving a lot of requests right now. Please wait a few minutes and try again.';
          _connectionStatus = 'Rate limit exceeded';
        } else if (e.toString().contains('Authentication') || 
                   e.toString().contains('401')) {
          errorMessage = '🔑 Authentication issue.\n\nThere\'s a problem with the AI service configuration. Please contact support.';
          _connectionStatus = 'Authentication failed';
          _isConnected = false;
        } else if (e.toString().contains('503') || 
                   e.toString().contains('Service unavailable')) {
          errorMessage = '🔧 Service temporarily unavailable.\n\nThe AI service is currently overloaded. Please try again in a few minutes.';
          _connectionStatus = 'Service overloaded';
        } else {
          errorMessage = '❌ I\'m having trouble processing your request.\n\nThis might be a temporary issue. Please try again in a moment.';
          _connectionStatus = 'Processing error';
        }

        _messages.add(
          ChatMessage(
            text: errorMessage,
            isUser: false,
            timestamp: DateTime.now(),
            isError: true,
          ),
        );
        _isTyping = false;
      });
    }

    if (predefinedMessage == null) {
      _messageController.clear();
    }
    _scrollToBottom();
  }

  Future<String> _getCropAdviceWithWeather(String message, MistralAIService mistralAIService) async {
    try {
      // Try to get current weather for context
      final weatherService = Provider.of<WeatherService>(context, listen: false);
      final weather = await weatherService.getWeatherByLocation();
      
      final weatherContext = '''
      Current Weather Conditions:
      - Location: ${weather.cityName}, ${weather.countryCode}
      - Temperature: ${weather.temperature}°C
      - Condition: ${weather.mainCondition}
      - Humidity: ${weather.humidity}%
      - Wind Speed: ${weather.windSpeed} km/h
      ''';
      
      final prompt = '''Given the following weather conditions:
      $weatherContext
      
      And the user's question about: $message
      
      Please provide specific agricultural advice considering the current weather conditions. Include any relevant recommendations for crop care, irrigation, or other weather-sensitive farming practices.
      
      Crop type: ${_extractCropType(message)}
      
      Please provide a detailed response that helps the farmer make informed decisions based on these conditions.''';
      
      return await mistralAIService.chatWithAI(prompt);
    } catch (e) {
      print('Weather data unavailable, using simple chat: $e');
      // Fallback to simple chat if weather data is unavailable
      return await mistralAIService.chatWithAI(message);
    }
  }

  bool _isCropSpecificQuery(String message) {
    final cropKeywords = [
      'crop', 'plant', 'grow', 'cultivation', 'farming', 'harvest',
      'rice', 'wheat', 'corn', 'maize', 'tomato', 'potato', 'cotton',
      'sugarcane', 'soybean', 'vegetables', 'fruits'
    ];
    
    final messageLower = message.toLowerCase();
    return cropKeywords.any((keyword) => messageLower.contains(keyword));
  }

  String _extractCropType(String message) {
    const crops = [
      'rice', 'wheat', 'corn', 'maize', 'tomato', 'potato', 'cotton',
      'sugarcane', 'soybean', 'sunflower', 'mustard', 'barley',
      'onion', 'garlic', 'carrot', 'cabbage', 'cauliflower',
      'brinjal', 'okra', 'chilli', 'pepper', 'cucumber'
    ];
    
    final messageLower = message.toLowerCase();
    for (final crop in crops) {
      if (messageLower.contains(crop)) {
        return crop;
      }
    }
    return 'general crops';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat History'),
        content: const Text('Are you sure you want to clear all messages? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
                _addWelcomeMessage();
              });
              _testConnection();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showDebugInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Information'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Connection Status: $_connectionStatus'),
              const SizedBox(height: 8),
              Text('Messages in chat: ${_messages.length}'),
              const SizedBox(height: 8),
              Text('Is Typing: $_isTyping'),
              const SizedBox(height: 8),
              Text('Is Connected: $_isConnected'),
              const SizedBox(height: 16),
              const Text('Environment Variables:', 
                style: TextStyle(fontWeight: FontWeight.bold)),
              Text('MISTRAL_API_KEY: ${dotenv.env['MISTRAL_API_KEY']?.substring(0, 5) ?? 'Not found'}...'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Use AI Assistant'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ask me anything about farming and agriculture:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              
              Text('🌾 Crop Questions:'),
              Text('• "What crops should I plant in winter?"'),
              Text('• "How to grow tomatoes in sandy soil?"'),
              Text('• "Best fertilizer for wheat cultivation?"'),
              SizedBox(height: 8),
              
              Text('🐛 Problem Solving:'),
              Text('• "My tomato leaves are turning yellow"'),
              Text('• "How to treat fungal infection in crops?"'),
              Text('• "Pest control for vegetable garden"'),
              SizedBox(height: 8),
              
              Text('🌧️ Weather & Farming:'),
              Text('• "Should I irrigate during monsoon?"'),
              Text('• "Farming activities for hot weather"'),
              Text('• "Preparing crops for winter"'),
              SizedBox(height: 12),
              
              Text(
                'Tips for better responses:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Be specific about your crop and location'),
              Text('• Describe problems clearly with details'),
              Text('• Ask follow-up questions for clarification'),
              Text('• Use simple, clear language'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Crop Advisor'),
            const SizedBox(height: 2),
            Text(
              _connectionStatus ?? 'Connecting...',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _isConnected ? Colors.green[200] : Colors.orange[200],
                    fontSize: 12,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Help',
            onPressed: _showHelpDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reconnect',
            onPressed: _testConnection,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'clear') _clearChat();
              if (value == 'debug') _showDebugInfo();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Text('Clear Chat'),
              ),
              const PopupMenuItem(
                value: 'debug',
                child: Text('Debug Info'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _messages[index],
            ),
          ),
          
          // Quick Suggestions (show when chat is empty or just welcome message)
          if (_messages.length <= 1)
            Container(
              height: 50,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _quickSuggestions.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        _quickSuggestions[index],
                        style: const TextStyle(fontSize: 11),
                      ),
                      onPressed: _isTyping 
                          ? null 
                          : () => _sendMessage(predefinedMessage: _quickSuggestions[index]),
                      backgroundColor: AppColors.primaryColor.withValues(alpha: 0.1),
                      side: BorderSide(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 8),

          // Input Area
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.grey[300]!,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _messageController,
                        decoration: const InputDecoration(
                          hintText: 'Type your message...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        enabled: !_isTyping,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: _isTyping ? Colors.grey : AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: _isTyping
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white),
                      onPressed: _isTyping ? null : () => _sendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
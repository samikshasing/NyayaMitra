
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({
    required this.text,
    required this.isUser,
  });
}

class _AssistantScreenState extends State<AssistantScreen> {
  // Android emulator address for a backend running on your PC.
  // For your physical phone, we will configure the correct URL later.

  static const String _backendUrl =
      'http://50.0.0.81:5000/chat';


  static const Color primaryColor = Color(0xFF174A70);

  final TextEditingController _messageController =
  TextEditingController();

  final ScrollController _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text:
      'Hello! Welcome to NyayaMitra. 👋\n\n'
          'I can help you understand Indian laws, legal rights, '
          'and general legal procedures in simple language.\n\n'
          'What would you like to know?',
      isUser: false,
    ),
  ];

  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? suggestedQuestion]) async {
    final question =
    (suggestedQuestion ?? _messageController.text).trim();

    if (question.isEmpty || _isLoading) return;

    _messageController.clear();

    setState(() {
      _messages.add(_ChatMessage(text: question, isUser: true));
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final response = await http
          .post(
        Uri.parse(_backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': question}),
      )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.body}',
        );
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        throw Exception('Unexpected server response: ${response.body}');
      }

      final answer = data['answer'];

      if (answer is! String || answer.trim().isEmpty) {
        throw Exception('No answer returned: ${response.body}');
      }

      if (!mounted) return;

      setState(() {
        _messages.add(_ChatMessage(text: answer, isUser: false));
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _messages.add(const _ChatMessage(
          text: 'Request timed out. Check that the backend is responding.',
          isUser: false,
        ));
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add(_ChatMessage(
          text: 'DEBUG ERROR: $e',
          isUser: false,
        ));
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  Widget _buildMessageBubble(_ChatMessage message) {
    return Align(
      alignment: message.isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: message.isUser
              ? primaryColor
              : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(message.isUser ? 18 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SelectableText(
          message.text,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: message.isUser
                ? Colors.white
                : const Color(0xFF263238),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestions() {
    final questions = [
      'How do I report online fraud?',
      'What is an FIR?',
      'What are my consumer rights?',
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: questions.map((question) {
          return ActionChip(
            label: Text(question),
            backgroundColor: Colors.white,
            side: const BorderSide(
              color: Color(0xFFD6E1EA),
            ),
            onPressed: _isLoading
                ? null
                : () => _sendMessage(question),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              radius: 19,
              child: Icon(
                Icons.balance,
                color: primaryColor,
                size: 23,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NyayaMitra AI',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Legal Awareness Assistant',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _buildMessageBubble(_messages[index]);
                },
              ),
            ),

            if (_messages.length == 1) _buildSuggestions(),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 4, 18, 12),
                child: Row(
                  children: [
                    SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('NyayaMitra is preparing an answer...'),
                  ],
                ),
              ),

            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE0E6ED)),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Ask a legal question...',
                        filled: true,
                        fillColor: const Color(0xFFF3F6FA),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: IconButton.filled(
                      onPressed:
                      _isLoading ? null : () => _sendMessage(),
                      style: IconButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.send_rounded),
                      tooltip: 'Send question',
                    ),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(
                'For legal awareness only. Verify important matters '
                    'with official sources or a qualified lawyer.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

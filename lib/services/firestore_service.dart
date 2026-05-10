import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/widgets/chat_bubble.dart';
import 'package:shtatzania_ime_new/widgets/typing_bubble.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';

class AIAssistantScreen extends StatefulWidget {
  final int? week;
  final int? day;

  const AIAssistantScreen({super.key, this.week, this.day});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIService _aiService = AIService();
  final AuthService _authService = AuthService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool _isLoading = false;

  final List<String> _suggestions = [
    "Çfarë duhet të ha?",
    "A mund të ushtrohem?",
    "Zhvillimi i bebes këtë javë",
    "Si të fle më mirë?"
  ];

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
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

  Future<void> _handleSend([String? text]) async {
    final messageText = text ?? _controller.text.trim();
    final user = _authService.currentUser;
    if (messageText.isEmpty || _isLoading || user == null) return;

    if (text == null) _controller.clear();

    setState(() => _isLoading = true);

    try {
      // 1. Save User Message to Firestore
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('ai_chats')
          .add({
        'role': 'user',
        'text': messageText,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _scrollToBottom();

      // 2. Get AI Response
      final response = await _aiService.getResponse(
        messageText,
        week: widget.week,
        day: widget.day,
      );

      // 3. Save AI Response to Firestore
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('ai_chats')
          .add({
        'role': 'assistant',
        'text': response,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Chat Logic Error: $e");
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('ai_chats')
          .add({
        'role': 'assistant',
        'text': "Ndodhi një gabim. Ju lutem provoni përsëri.",
        'createdAt': FieldValue.serverTimestamp(),
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  Stream<QuerySnapshot> _getChatHistory(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('ai_chats')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  Future<void> _clearHistory(String userId) async {
    final snapshots = await _db
        .collection('users')
        .doc(userId)
        .collection('ai_chats')
        .get();
    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9FB),
      appBar: AppBar(
        title: const Text('Asistenti AI', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => _showClearDialog(user?.uid),
          )
        ],
      ),
      body: Column(
        children: [
          const BannerAdWidget(),
          Expanded(
            child: user == null
                ? const Center(child: Text("Ju lutem hyni në llogari"))
                : StreamBuilder<QuerySnapshot>(
              stream: _getChatHistory(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Gabim: ${snapshot.error}'));
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty && !_isLoading) {
                  return _buildWelcomeView();
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemCount: docs.length + (_isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_isLoading && index == 0) {
                      return const TypingBubble();
                    }

                    final docIndex = _isLoading ? index - 1 : index;
                    if (docIndex < 0 || docIndex >= docs.length) {
                      return const SizedBox.shrink();
                    }

                    final data = docs[docIndex].data() as Map<String, dynamic>;
                    return ChatBubble(
                      text: data['text'] ?? '',
                      isMe: data['role'] == 'user',
                    );
                  },
                );
              },
            ),
          ),
          if (!_isLoading) _buildSuggestions(),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildWelcomeView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assistant, size: 64, color: Theme.of(context).colorScheme.primary.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text(
              'Përshëndetje! Jam asistenti juaj AI.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text(
              'Mund të më pyesni për çdo gjë rreth shtatzënisë suaj.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDialog(String? uid) {
    if (uid == null) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fshi Historinë?'),
        content: const Text('Dëshironi të fshini të gjithë bisedën me asistentin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anulo')),
          TextButton(
              onPressed: () {
                _clearHistory(uid);
                Navigator.pop(context);
              },
              child: const Text('Fshi', style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _suggestions.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ActionChip(
              label: Text(_suggestions[index], style: const TextStyle(fontSize: 13)),
              backgroundColor: Colors.white,
              onPressed: () => _handleSend(_suggestions[index]),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.15)),
              elevation: 0,
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 12
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Pyet asistentin...',
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onSubmitted: (_) => _handleSend(),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: _isLoading ? Colors.grey[200] : Theme.of(context).colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                Icons.send_rounded,
                color: _isLoading ? Colors.grey : Theme.of(context).colorScheme.primary,
                size: 22,
              ),
              onPressed: _isLoading ? null : () => _handleSend(),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/widgets/chat_bubble.dart';
import 'package:shtatzania_ime_new/widgets/typing_bubble.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/widgets/ai_disclaimer_popup.dart';
import 'package:shtatzania_ime_new/theme/app_theme.dart';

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
    "Zhvillimi i bebes",
    "Si të fle më mirë?"
  ];

  @override
  void initState() {
    super.initState();
    _checkDisclaimer();
  }

  Future<void> _checkDisclaimer() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAccepted = prefs.getBool('ai_disclaimer_accepted') ?? false;

    if (!hasAccepted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showAiDisclaimer();
      });
    }
  }

  void _showAiDisclaimer() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AiDisclaimerPopup(
        onAccept: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('ai_disclaimer_accepted', true);
          if (mounted) Navigator.pop(context);
        },
        onDecline: () {
          Navigator.pop(context); // Close popup
          Navigator.pop(context); // Go back from AI screen
        },
      ),
    );
  }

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

      final response = await _aiService.getResponse(
        messageText,
        week: widget.week,
        day: widget.day,
      );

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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ndodhi një gabim. Provoni përsëri.')),
        );
      }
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
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Asistenti AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: AppTheme.textSecondary),
            onPressed: () => _showClearDialog(user?.uid),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildMedicalDisclaimerBanner(),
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

                      final docs = snapshot.data?.docs ?? [];

                      if (docs.isEmpty && !_isLoading) {
                        return _buildWelcomeView();
                      }

                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(top: 20, bottom: 20),
                        itemCount: docs.length + (_isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (_isLoading && index == docs.length) {
                            return const TypingBubble();
                          }

                          final data = docs[index].data() as Map<String, dynamic>;
                          return ChatBubble(
                            text: data['text'] ?? '',
                            isMe: data['role'] == 'user',
                          );
                        },
                      );
                    },
                  ),
          ),
          _buildBottomArea(),
        ],
      ),
    );
  }

  Widget _buildMedicalDisclaimerBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.amber.withOpacity(0.05),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 14, color: AppTheme.textSecondary.withOpacity(0.7)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Përgjigjet e AI janë informuese. Ky app nuk ofron diagnoza ose trajtime mjekësore.',
              style: TextStyle(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 48, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 24),
            Text(
              'Si mund t\'ju ndihmoj sot?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              'Jam këtu për t\'ju shoqëruar dhe dhënë informacione të dobishme gjatë shtatzënisë suaj.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Fshi Historinë?'),
        content: const Text('Dëshironi të fshini të gjithë bisedën me asistentin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              _clearHistory(uid);
              Navigator.pop(context);
            },
            child: const Text('Fshi', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomArea() {
    return Container(
      padding: EdgeInsets.only(
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 16,
        left: 20,
        right: 20,
      ),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isLoading) _buildSuggestions(),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [AppTheme.softShadow],
                  ),
                  child: TextField(
                    controller: _controller,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: 'Shkruaj një mesazh...',
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _isLoading ? null : () => _handleSend(),
                child: Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: _isLoading ? Colors.grey[300] : AppTheme.primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: _isLoading ? [] : [AppTheme.primaryShadow],
                  ),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _suggestions.map((text) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ActionChip(
            label: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            backgroundColor: Colors.white,
            labelStyle: const TextStyle(color: AppTheme.textPrimary),
            onPressed: () => _handleSend(text),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.1)),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
        )).toList(),
      ),
    );
  }
}

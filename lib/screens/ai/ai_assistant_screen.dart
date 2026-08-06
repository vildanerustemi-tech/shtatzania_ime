import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shtatzania_ime_new/services/ai_service.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:shtatzania_ime_new/widgets/chat_bubble.dart';
import 'package:shtatzania_ime_new/widgets/typing_bubble.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/widgets/ai_disclaimer_popup.dart';
import 'package:shtatzania_ime_new/services/ad_service.dart';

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

  // Premium Wellbeing Design System
  static const kPrimary = Color(0xFFFF5F9E);
  static const kBackground = Color(0xFFFFF7FA);
  static const kWhite = Colors.white;
  static const kTextDark = Color(0xFF2D3142);
  static const kTextGrey = Color(0xFF6B7280);
  static const kCardRadius = 28.0;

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
          Navigator.pop(context); 
          Navigator.pop(context); 
        },
      ),
    );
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
      
      // Optimizimi: Shfaq reklamen pas pergjigjes se AI (sipas rregullit te frekuences)
      AdService().showInterstitialAd();
      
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
      }
    }
  }

  Stream<QuerySnapshot> _getChatHistory(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('ai_chats')
        .orderBy('createdAt', descending: true)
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

    return Theme(
      data: Theme.of(context).copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          primary: kPrimary,
        ),
      ),
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kTextDark, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Asistenti AI',
            style: TextStyle(color: kTextDark, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: kPrimary),
              onPressed: () => _showClearDialog(user?.uid),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildMedicalDisclaimerBanner(),
              Expanded(
                child: user == null
                    ? const Center(child: Text("Ju lutem hyni në llogari"))
                    : StreamBuilder<QuerySnapshot>(
                        stream: _getChatHistory(user.uid),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                            return const Center(child: CircularProgressIndicator(color: kPrimary));
                          }

                          final docs = snapshot.data?.docs ?? [];

                          if (docs.isEmpty && !_isLoading) {
                            return _buildWelcomeView();
                          }

                          return ListView.builder(
                            controller: _scrollController,
                            reverse: true,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(vertical: 10),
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
              _buildBottomArea(),
            ],
          ),
        ),
        bottomNavigationBar: const BannerAdWidget(),
      ),
    );
  }

  Widget _buildMedicalDisclaimerBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        border: Border(bottom: BorderSide(color: Colors.blue.withOpacity(0.1))),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF1976D2)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Përgjigjet e AI janë informuese. Konsultohuni me mjekun tuaj për diagnoza.',
              style: TextStyle(fontSize: 11, color: Color(0xFF1976D2), fontWeight: FontWeight.w600),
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
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: kWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: kPrimary.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 56, color: kPrimary),
            ),
            const SizedBox(height: 32),
            const Text(
              'Si mund t\'ju ndihmoj sot?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTextDark, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'Jam shoqëruesi juaj inteligjent për çdo pyetje rreth rrugëtimit tuaj të shtatzënisë.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: kTextGrey, height: 1.5, fontWeight: FontWeight.w500),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kCardRadius)),
        title: const Text('Fshi Historinë?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text('Dëshironi të fshini të gjithë bisedën me asistentin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo', style: TextStyle(color: kTextGrey, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () {
              _clearHistory(uid);
              Navigator.pop(context);
            },
            child: const Text('Fshi', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12), // Reduktuar padding-un e poshtem sepse kemi Banner poshte
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isLoading) _buildSuggestions(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: kBackground,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _controller,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kTextDark),
                    decoration: const InputDecoration(
                      hintText: 'Shkruaj një mesazh...',
                      hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _isLoading ? null : () => _handleSend(),
                child: Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: _isLoading ? Colors.grey[300] : kPrimary,
                    shape: BoxShape.circle,
                    boxShadow: _isLoading ? [] : [
                      BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: const Icon(Icons.send_rounded, color: kWhite, size: 24),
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
            label: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            backgroundColor: kWhite,
            labelStyle: const TextStyle(color: kPrimary),
            onPressed: () => _handleSend(text),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
            side: BorderSide(color: kPrimary.withOpacity(0.1)),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
        )).toList(),
      ),
    );
  }
}

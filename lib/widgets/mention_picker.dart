import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';
import 'package:shtatzania_ime_new/l10n/generated/app_localizations.dart';

class MentionPicker extends StatefulWidget {
  final Function(Map<String, dynamic> user) onUserSelected;

  const MentionPicker({super.key, required this.onUserSelected});

  @override
  State<MentionPicker> createState() => _MentionPickerState();
}

class _MentionPickerState extends State<MentionPicker> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  List<DocumentSnapshot> _results = [];
  bool _isLoading = false;
  bool _isMoreLoading = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastDoc;
  String _currentQuery = '';
  int _searchSessionId = 0;

  // SAFE ROLLOUT FLAG
  // Set this to true ONLY after deploying Cloud Functions and the new author index.
  // When false, the picker queries the 'users' collection (legacy behavior).
  static const bool _useSecureIndex = false;
  static const String _indexPath = "forum_metadata/authors/index";

  @override
  void initState() {
    super.initState();
    _performSearch('');
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isMoreLoading && _hasMore && !_isLoading) {
        _performSearch(_searchController.text, isLoadMore: true);
      }
    }
  }

  Future<void> _performSearch(String query, {bool isLoadMore = false}) async {
    final normalizedQuery = query.toLowerCase().trim();
    final int currentSession = ++_searchSessionId;

    if (!isLoadMore) {
      setState(() {
        _isLoading = true;
        _results = [];
        _lastDoc = null;
        _hasMore = true;
        _currentQuery = normalizedQuery;
      });
    } else {
      setState(() => _isMoreLoading = true);
    }

    try {
      Query firestoreQuery;

      if (_useSecureIndex) {
        // Advanced index: suggests only eligible forum authors, case-insensitive server-side search
        firestoreQuery = _db.collection(_indexPath).orderBy('normalizedName');
        if (normalizedQuery.isNotEmpty) {
          firestoreQuery = firestoreQuery
              .where('normalizedName', isGreaterThanOrEqualTo: normalizedQuery)
              .where('normalizedName', isLessThanOrEqualTo: '$normalizedQuery\uf8ff');
        }
      } else {
        // Legacy: query users collection
        firestoreQuery = _db.collection('users').orderBy('fullName');
        if (normalizedQuery.isNotEmpty) {
          // Note: Legacy search might be case-sensitive depending on Firestore data
          firestoreQuery = firestoreQuery
              .where('fullName', isGreaterThanOrEqualTo: query)
              .where('fullName', isLessThanOrEqualTo: '$query\uf8ff');
        }
      }

      firestoreQuery = firestoreQuery.limit(20);

      if (_lastDoc != null) {
        firestoreQuery = firestoreQuery.startAfterDocument(_lastDoc!);
      }

      final snapshot = await firestoreQuery.get();

      if (!mounted || currentSession != _searchSessionId) return;

      setState(() {
        if (isLoadMore) {
          // Prevent duplicate suggestions
          final existingIds = _results.map((d) => d.id).toSet();
          final newDocs = snapshot.docs.where((d) => !existingIds.contains(d.id)).toList();
          _results.addAll(newDocs);
          _isMoreLoading = false;
        } else {
          _results = snapshot.docs;
          _isLoading = false;
        }

        if (snapshot.docs.length < 20) {
          _hasMore = false;
        } else {
          _lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
        }
      });
    } catch (e) {
      debugPrint("Mention Search Error: $e");
      if (mounted && currentSession == _searchSessionId) {
        setState(() {
          _isLoading = false;
          _isMoreLoading = false;
        });

        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n?.errorGeneric(e.toString()) ?? "Error loading users")),
        );
      }
    }
  }

  void _onSearchChanged(String val) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(val);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const kPrimary = Color(0xFFFF5F9E);
    const kTextDark = Color(0xFF2D3142);
    const kTextGrey = Color(0xFF6B7280);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.forumMention,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: kTextDark,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search_rounded, color: kPrimary),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: kPrimary))
              : _results.isEmpty
                ? _buildEmptyState(l10n)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _results.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _results.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: CircularProgressIndicator(color: kPrimary, strokeWidth: 2)),
                        );
                      }

                      final doc = _results[index];
                      final data = doc.data() as Map<String, dynamic>;

                      // Handle field mapping between collections
                      final name = data['displayName'] ?? data['fullName'] ?? 'Përdorues';
                      final uid = data['userId'] ?? data['uid'] ?? doc.id;
                      final photoUrl = data['photoUrl'];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: UserAvatar(
                          photoUrl: photoUrl,
                          displayName: name,
                          radius: 22,
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: kTextDark),
                        ),
                        subtitle: Text(
                          "@${name.toString().toLowerCase().replaceAll(' ', '')}",
                          style: TextStyle(color: kTextGrey.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        onTap: () {
                          final Map<String, dynamic> result = Map<String, dynamic>.from(data);
                          result['uid'] = uid; // Ensure uid key is present for the parent screens
                          widget.onUserSelected(result);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_rounded, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(l10n.noResultsFound, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shtatzania_ime_new/models/forum_post.dart';
import 'package:shtatzania_ime_new/screens/forum/comments_screen.dart';
import 'package:shtatzania_ime_new/screens/forum/create_post_screen.dart';
import 'package:shtatzania_ime_new/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shtatzania_ime_new/widgets/banner_ad_widget.dart';
import 'package:shtatzania_ime_new/widgets/user_avatar.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  String _selectedCategory = 'Të gjitha';

  final List<String> _categories = [
    'Të gjitha',
    'Simptomat',
    'Ushqimi',
    'Takimet',
    'Lëvizjet e bebes',
    'Përgatitja për lindje',
    'Mbështetje'
  ];

  void _showEditPostDialog(ForumPost post) {
    final titleController = TextEditingController(text: post.title);
    final contentController = TextEditingController(text: post.content);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ndrysho Postimin'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Titulli'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Përmbajtja'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty || contentController.text.trim().isEmpty) {
                return;
              }
              await _db.collection('forum_posts').doc(post.id).set({
                'title': titleController.text.trim(),
                'content': contentController.text.trim(),
                'updatedAt': FieldValue.serverTimestamp(),
              }, SetOptions(merge: true));
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Ruaj'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String postId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('A je i sigurt?'),
        content: const Text('A dëshiron ta fshish këtë postim?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anulo'),
          ),
          TextButton(
            onPressed: () async {
              await _db.collection('forum_posts').doc(postId).delete();
              final comments = await _db.collection('forum_comments').where('postId', isEqualTo: postId).get();
              for (var doc in comments.docs) {
                await doc.reference.delete();
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Fshi', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Komuniteti'),
      ),
      body: Column(
        children: [
          const BannerAdWidget(),
          _buildCategories(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('forum_posts')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Ndodhi një gabim gjatë ngarkimit.'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                var posts = snapshot.data!.docs
                    .map((doc) => ForumPost.fromFirestore(doc))
                    .toList();

                if (_selectedCategory != 'Të gjitha') {
                  posts = posts.where((p) => p.category == _selectedCategory).toList();
                }

                if (posts.isEmpty) return _buildEmptyState();

                const int adInterval = 4;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length + (posts.length ~/ adInterval),
                  itemBuilder: (context, index) {
                    if (index != 0 && index % (adInterval + 1) == adInterval) {
                      return const Padding(
                        padding: EdgeInsets.only(bottom: 16.0),
                        child: BannerAdWidget(),
                      );
                    }

                    final postIndex = index - (index ~/ (adInterval + 1));
                    if (postIndex >= posts.length) return null;

                    return _buildPostCard(context, posts[postIndex]);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_authService.currentUser == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ju lutem hyni në llogari për të postuar')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreatePostScreen()),
          );
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.forum_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Nuk ka postime ende',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() {
                  _selectedCategory = cat;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey[200]!),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, ForumPost post) {
    final bool isOwner = _authService.currentUser?.uid == post.userId;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => CommentsScreen(
                  postId: post.id,
                  postTitle: post.title,
                )
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(
                    photoUrl: post.userPhotoUrl,
                    displayName: post.userName,
                    radius: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.userName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          DateFormat('dd/MM HH:mm').format(post.createdAt),
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (isOwner)
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _showEditPostDialog(post);
                        } else if (value == 'delete') {
                          _showDeleteConfirmation(post.id);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Ndrysho')),
                        const PopupMenuItem(value: 'delete', child: Text('Fshi', style: TextStyle(color: Colors.red))),
                      ],
                      icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      post.category,
                      style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                post.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                post.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[800]),
              ),
              if (post.updatedAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    '(e përditësuar)',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500], fontStyle: FontStyle.italic),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildPostAction(Icons.favorite_border, post.likes.toString()),
                  const SizedBox(width: 20),
                  _buildPostAction(Icons.chat_bubble_outline, post.commentCount.toString()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostAction(IconData icon, String count) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(count, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:modify/Models/community_post.dart';
import 'package:modify/Service/community_service.dart';
import 'package:provider/provider.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _postController = TextEditingController();
  List<CommunityPost> _posts = [];

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final communityService = Provider.of<CommunityService>(context, listen: false);
    final posts = await communityService.getPosts();
    setState(() {
      _posts = posts;
    });
  }

  @override
  Widget build(BuildContext context) {
    final communityService = Provider.of<CommunityService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Support'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Create post section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _postController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Share something with the community...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    if (_postController.text.isNotEmpty) {
                      await communityService.addPost(_postController.text);
                      _postController.clear();
                      _loadPosts(); // Refresh the posts
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Posted to community!')),
                      );
                    }
                  },
                  child: const Text('Share with Community'),
                ),
              ],
            ),
          ),
          const Divider(),
          // Community posts
          Expanded(
            child: _posts.isEmpty
                ? const Center(
              child: Text('No community posts yet. Be the first to share!'),
            )
                : ListView.builder(
              itemCount: _posts.length,
              itemBuilder: (context, index) {
                return _buildPostCard(_posts[index], communityService);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(CommunityPost post, CommunityService communityService) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    post.userName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  post.userName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  _formatDate(post.timestamp),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(post.content),
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () async {
                    await communityService.likePost(post.id);
                    _loadPosts(); // Refresh to show updated like count
                  },
                ),
                Text(post.likes.toString()),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.comment),
                  onPressed: () {
                    _showCommentDialog(post, communityService);
                  },
                ),
                Text(post.comments.length.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCommentDialog(CommunityPost post, CommunityService communityService) {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add a comment'),
          content: TextField(
            controller: commentController,
            decoration: const InputDecoration(hintText: 'Write your comment...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (commentController.text.isNotEmpty) {
                  await communityService.addComment(post.id, commentController.text);
                  _loadPosts(); // Refresh to show new comment
                  Navigator.pop(context);
                }
              },
              child: const Text('Post'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
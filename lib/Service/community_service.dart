import 'package:hive/hive.dart';
import 'package:modify/Models/community_post.dart';

class CommunityService {
  static const String _boxName = 'community_posts';
  late Box<CommunityPost> _postsBox;

  Future<void> init() async {
    if (!Hive.isAdapterRegistered(CommunityPostAdapter().typeId)) {
      Hive.registerAdapter(CommunityPostAdapter());
    }
    _postsBox = await Hive.openBox<CommunityPost>(_boxName);
  }

  Future<void> addPost(String content) async {
    final post = CommunityPost(
      content: content,
      userName: 'You', // In a real app, this would come from user authentication
      timestamp: DateTime.now(),
      likes: 0,
      comments: [],
    );

    await _postsBox.add(post);
  }

  Future<List<CommunityPost>> getPosts() async {
    // Return posts sorted by timestamp (newest first)
    final posts = _postsBox.values.toList();
    posts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return posts;
  }

  Future<void> likePost(String postId) async {
    final post = _postsBox.values.firstWhere((post) => post.id == postId);
    post.likes += 1;
    await post.save();
  }

  Future<void> addComment(String postId, String comment) async {
    final post = _postsBox.values.firstWhere((post) => post.id == postId);
    post.comments.add(comment);
    await post.save();
  }

  Future<void> close() async {
    await _postsBox.close();
  }
}
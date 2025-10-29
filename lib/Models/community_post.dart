import 'package:hive/hive.dart';

part 'community_post.g.dart';

@HiveType(typeId: 2)
class CommunityPost {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final String userName;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  int likes;

  @HiveField(5)
  List<String> comments;

  CommunityPost({
    String? id,
    required this.content,
    required this.userName,
    required this.timestamp,
    this.likes = 0,
    this.comments = const [],
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  // Helper method to save the post
  Future<void> save() async {
    final box = await Hive.openBox<CommunityPost>('community_posts');
    final index = box.values.toList().indexWhere((post) => post.id == id);
    if (index != -1) {
      await box.putAt(index, this);
    }
  }
}
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app/models/post_model.dart';
import 'package:social_media_app/models/user_model.dart';
import 'package:social_media_app/services/firebase_service.dart';
import 'package:social_media_app/theme/app_theme.dart';
import 'package:social_media_app/screens/post_view_screen.dart';

class OtherUserProfileScreen extends StatefulWidget {
  final String userId;
  const OtherUserProfileScreen({super.key, required this.userId});

  @override
  State<OtherUserProfileScreen> createState() => _OtherUserProfileScreenState();
}

class _OtherUserProfileScreenState extends State<OtherUserProfileScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel>(
      stream: _firebaseService.getUserProfile(widget.userId),
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = userSnapshot.data!;
        final isFollowing = user.followers.contains(_currentUserId);

        return StreamBuilder<List<PostModel>>(
          stream: _firebaseService.getPosts(),
          builder: (context, postSnapshot) {
            final allPosts = postSnapshot.data ?? [];
            final userPosts = allPosts.where((post) => post.userId == widget.userId).toList();

            return DefaultTabController(
              length: 1, // Only one tab for other users
              child: Scaffold(
                appBar: AppBar(
                  title: Text(user.username),
                  backgroundColor: AppTheme.bg,
                ),
                body: NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: _buildProfileHeader(user, userPosts.length, isFollowing),
                      ),
                    ];
                  },
                  body: _buildPostsGrid(postSnapshot, userPosts),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfileHeader(UserModel user, int postCount, bool isFollowing) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(user.avatarUrl),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatColumn('Posts', postCount.toString()),
                    _buildStatColumn('Followers', user.followers.length.toString()),
                    _buildStatColumn('Following', user.following.length.toString()),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (isFollowing) {
                  _firebaseService.unfollowUser(_currentUserId!, widget.userId);
                } else {
                  _firebaseService.followUser(_currentUserId!, widget.userId);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isFollowing ? AppTheme.surface : AppTheme.accent,
                foregroundColor: isFollowing ? AppTheme.textPrimary : Colors.black,
              ),
              child: Text(isFollowing ? 'Unfollow' : 'Follow'),
            ),
          ),
        ],
      ),
    );
  }

  Column _buildStatColumn(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildPostsGrid(AsyncSnapshot<List<PostModel>> snapshot, List<PostModel> userPosts) {
     if (snapshot.connectionState == ConnectionState.waiting && userPosts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (userPosts.isEmpty) {
      return const Center(child: Text('This user hasn\'t posted anything yet.'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: userPosts.length,
      itemBuilder: (context, index) {
        final post = userPosts[index];
        return GestureDetector(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PostViewScreen(post: post))),
          child: Image.network(post.imageUrl, fit: BoxFit.cover, errorBuilder: (c,o,s) => Container(color: AppTheme.surface,)),
        );
      },
    );
  }
}

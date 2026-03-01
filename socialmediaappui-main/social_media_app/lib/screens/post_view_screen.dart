import 'package:flutter/material.dart';
import 'package:social_media_app/models/post_model.dart';
import 'package:social_media_app/widgets/post_card.dart';
import 'package:social_media_app/theme/app_theme.dart';

// This screen is responsible for displaying a single post in a focused view.
// It's used when a user taps on a post from the Explore screen or their profile grid.
class PostViewScreen extends StatelessWidget {
  // It receives a `PostModel` object, which contains all the data for the post
  // that needs to be displayed.
  final PostModel post;

  const PostViewScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        // The app bar shows the username of the person who created the post.
        title: Text(post.username), 
        backgroundColor: AppTheme.bg,
        elevation: 0,
      ),
      body: Center(
        // The main content of the screen is simply the PostCard widget.
        // We pass all the necessary data from the `post` object into the PostCard.
        child: PostCard(
          authorId: post.userId,
          username: post.username,
          location: post.location,
          avatarUrl: post.avatarUrl,
          imageUrl: post.imageUrl,
          likes: post.likes,
          comments: post.comments,
          caption: post.caption,
          postId: post.id,
          timestamp: post.timestamp,
          likedBy: post.likedBy,
        ),
      ),
    );
  }
}

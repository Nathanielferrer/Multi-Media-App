import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/models/comment_model.dart';
import 'package:social_media_app/screens/comments_screen.dart';
import 'package:social_media_app/screens/likers_screen.dart';
import 'package:social_media_app/screens/other_user_profile_screen.dart';
import 'package:social_media_app/theme/app_theme.dart';
import 'package:social_media_app/services/firebase_service.dart';

// This file defines a custom widget, PostCard.
// A custom widget is like a reusable UI blueprint. Its only job is to display the
// data it is given in a consistent and beautiful way.
class PostCard extends StatefulWidget {
  // These are the properties (the data) that this widget requires to build itself.
  // Screens like FeedScreen will create a PostCard and pass in this data.
  final String username;
  final String location;
  final String avatarUrl;
  final String imageUrl;
  final int likes;
  final int comments;
  final String caption;
  final String postId;
  final String authorId;
  final DateTime timestamp;
  final List<String> likedBy;

  const PostCard({
    super.key,
    required this.username,
    required this.location,
    required this.avatarUrl,
    required this.imageUrl,
    required this.likes,
    required this.comments,
    required this.caption,
    required this.postId,
    required this.authorId,
    required this.timestamp,
    required this.likedBy,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

// This is the State class for the PostCard. It is a StatefulWidget because it needs
// to manage data that can change over time, like whether a post is liked or not,
// and the current like count. This is called "local state".
class _PostCardState extends State<PostCard> with SingleTickerProviderStateMixin {
  late AnimationController _heartController; // For the like animation
  late Animation<double> _heartScale;
  final FirebaseService _firebaseService = FirebaseService();
  
  // These are state variables that can be updated within this widget.
  String? _currentUserId;
  bool _liked = false;
  int _likeCount = 0;
  late List<String> _currentLikedBy;

  @override
  void initState() {
    super.initState();
    // When the widget is first created, we initialize its state from the widget's properties.
    _currentUserId = FirebaseAuth.instance.currentUser?.uid;
    _liked = widget.likedBy.contains(_currentUserId);
    _likeCount = widget.likes;
    _currentLikedBy = List<String>.from(widget.likedBy);

    // Initialize the controller for the heart-bounce animation.
    _heartController = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _heartScale = Tween(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    // It's very important to dispose of controllers to prevent memory leaks.
    _heartController.dispose();
    super.dispose();
  }

  // --- USER ACTION HANDLERS ---
  // These methods are called when the user interacts with the buttons on the card.

  // Navigates to the profile screen of the post's author when their avatar or name is tapped.
  void _navigateToUserProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => OtherUserProfileScreen(userId: widget.authorId)),
    );
  }

  // Handles the logic for liking or unliking a post.
  Future<void> _toggleLike() async {
    if (_currentUserId == null) return;

    // This is an "optimistic update". We update the UI immediately for a snappy and responsive feel.
    setState(() {
      _liked ? _likeCount-- : _likeCount++;
      _liked ? _currentLikedBy.remove(_currentUserId) : _currentLikedBy.add(_currentUserId!);
      _liked = !_liked;
    });

    _heartController.forward().then((_) => _heartController.reverse());

    // Then, we send the update to Firebase in the background.
    try {
      await _firebaseService.likePost(widget.postId, _currentUserId!);
    } catch (e) {
      // If the Firebase update fails for some reason, we revert the UI to its original state
      // to maintain consistency with the backend data.
      setState(() {
         _liked ? _likeCount++ : _likeCount--;
        _liked ? _currentLikedBy.add(_currentUserId!) : _currentLikedBy.remove(_currentUserId);
         _liked = !_liked;
      });
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // Navigates to the screen showing all comments for this post.
  void _openComments() {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => CommentsScreen(postId: widget.postId)));
  }

  // Navigates to the screen showing all users who liked this post.
  void _openLikers() {
    if (_currentLikedBy.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => LikersScreen(userIds: _currentLikedBy)));
  }

  // Shows a confirmation dialog before deleting the post.
  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(child: const Text('No'), onPressed: () => Navigator.of(ctx).pop()),
          TextButton(
            child: const Text('Yes'),
            onPressed: () {
              Navigator.of(ctx).pop();
              _firebaseService.deletePost(widget.postId);
            },
          ),
        ],
      ),
    );
  }

  // This is the main build method that creates the UI of the PostCard.
  // It uses basic Flutter widgets like Container, Row, Column, Text, and Icon
  // to arrange the data it was given into a visually appealing layout.
  @override
  Widget build(BuildContext context) {
    final bool isAuthor = _currentUserId == widget.authorId;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section: Contains the user's avatar, username, and the delete menu.
          Padding(
            padding: const EdgeInsets.all(14),
            child: GestureDetector(
              onTap: _navigateToUserProfile,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 21,
                    backgroundImage: widget.avatarUrl.startsWith('http') 
                        ? NetworkImage(widget.avatarUrl) 
                        : AssetImage(widget.avatarUrl) as ImageProvider,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.username, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.textPrimary)),
                        Text(widget.location, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  // The "more" menu is only shown if the current user is the author of the post.
                  if (isAuthor)
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') _showDeleteConfirmation();
                      },
                      itemBuilder: (context) => [const PopupMenuItem(value: 'delete', child: Text('Delete Post'))],
                      child: const Icon(Icons.more_horiz, color: AppTheme.textSecondary),
                    )
                  else 
                    const SizedBox(width: 48), // An empty space to keep the layout consistent.
                ],
              ),
            ),
          ),

          // The Main Image of the post.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(widget.imageUrl, fit: BoxFit.cover, errorBuilder: (c, o, s) => Container(color: AppTheme.surface, child: const Icon(Icons.error))),
            )),
          ),

          // The Action Bar: Contains the Like, Comment, and Bookmark buttons.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _toggleLike,
                  child: ScaleTransition(
                    scale: _heartScale,
                    child: Icon(_liked ? Icons.favorite : Icons.favorite_border, color: _liked ? AppTheme.accentPink : AppTheme.textSecondary, size: 24),
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: _openComments,
                  child: const Icon(Icons.chat_bubble_outline, color: AppTheme.textSecondary, size: 22),
                ),
                const Spacer(),
                const Icon(Icons.bookmark_border, color: AppTheme.textSecondary, size: 22),
              ],
            ),
          ),

          // The tappable text that shows the like count.
          if (_likeCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0),
              child: GestureDetector(
                onTap: _openLikers,
                child: Text('$_likeCount likes', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 13)),
              ),
            ),

          // The post's caption.
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, top: 6, bottom: 4),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: '${widget.username} ', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textPrimary, fontSize: 13)),
                  TextSpan(text: widget.caption, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ),

          // The timestamp showing how long ago the post was made.
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, bottom: 14),
            child: Text(_formatTimeAgo(widget.timestamp), style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // A small helper function to format a DateTime object into a user-friendly string.
   String _formatTimeAgo(DateTime time) {
    final difference = DateTime.now().difference(time);
    if (difference.inDays > 1) return '${difference.inDays} days ago';
    if (difference.inDays == 1) return '1 day ago';
    if (difference.inHours > 1) return '${difference.inHours} hours ago';
    if (difference.inHours == 1) return '1 hour ago';
    if (difference.inMinutes > 1) return '${difference.inMinutes} minutes ago';
    return 'Just now';
  }
}

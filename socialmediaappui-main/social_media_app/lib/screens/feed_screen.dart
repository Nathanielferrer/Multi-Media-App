import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app/models/post_model.dart';
import 'package:social_media_app/models/story_model.dart';
import 'package:social_media_app/screens/create_story_screen.dart';
import 'package:social_media_app/screens/story_viewer_screen.dart';
import 'package:social_media_app/services/firebase_service.dart';
import 'package:social_media_app/theme/app_theme.dart';
import 'package:social_media_app/widgets/post_card.dart';
import 'package:social_media_app/widgets/story_bubble.dart';

// This screen is the main feed of the application.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  User? _user;

  @override
  void initState() {
    super.initState();
    // We get the current user once when the screen is first created.
    _user = FirebaseAuth.instance.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: AppTheme.bg,
          floating: true,
          title: RichText(
            text: const TextSpan(
              children: [
                TextSpan(text: 'GAME', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.accent, letterSpacing: 3)),
                TextSpan(text: 'FEED', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.textPrimary, letterSpacing: 3)),
              ],
            ),
          ),
        ),

        // --- DISPLAYING STORIES ---
        SliverToBoxAdapter(
          // The StreamBuilder is the key to real-time updates.
          // It listens to the stream of stories provided by our FirebaseService.
          child: StreamBuilder<List<StoryModel>>(
            stream: FirebaseService().getStories(),
            builder: (context, snapshot) {
              // While waiting for data, we show an empty box.
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 100);
              }
              
              final allStories = snapshot.data ?? [];
              // This logic groups stories by user to show them correctly in the viewer.
              final userStories = <String, List<StoryModel>>{};
              for (var story in allStories) {
                (userStories[story.userId] ??= []).add(story);
              }
              final storyBubbles = userStories.values.toList();

              // We use a ListView to display the story bubbles horizontally.
              return SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: storyBubbles.length + 1,
                  itemBuilder: (_, i) {
                    // The first bubble is always the 'Your Story' button.
                    if (i == 0) {
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CreateStoryScreen())),
                        child: StoryBubble(
                          name: 'Your Story',
                          imageUrl: _user?.photoURL ?? 'assets/images/profile.webp',
                          isOwn: true,
                        ),
                      );
                    }
                    
                    // For every other item, we create a tappable StoryBubble.
                    final userStoryList = storyBubbles[i - 1];
                    final firstStory = userStoryList.first;
                    final hasUnviewed = userStoryList.any((s) => !s.viewedBy.contains(_user?.uid));

                    return GestureDetector(
                      onTap: () {
                        // When tapped, it opens the StoryViewerScreen with the correct stories.
                        Navigator.push(context, MaterialPageRoute(builder: (_) => StoryViewerScreen(stories: userStoryList, initialIndex: 0)));
                      },
                      child: StoryBubble(
                        name: firstStory.name,
                        imageUrl: firstStory.imageUrl,
                        hasStory: hasUnviewed,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: Divider(color: AppTheme.divider, height: 1)),

        // --- DISPLAYING POSTS ---
        // This StreamBuilder works exactly like the one for stories.
        // It listens to the getPosts() stream from our FirebaseService.
        StreamBuilder<List<PostModel>>(
          stream: FirebaseService().getPosts(),
          builder: (context, snapshot) {
            // If the stream is waiting for data, show a loading spinner.
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
            }
            // If there are no posts, show a friendly message.
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const SliverFillRemaining(child: Center(child: Text('No posts yet.')));
            }

            // When the data arrives, it is a list of PostModel objects.
            final posts = snapshot.data!;
            // We use a SliverList to efficiently display the list of posts.
            return SliverList(delegate: SliverChildBuilderDelegate((context, index) {
              final post = posts[index];
              // For each item in the list, we create a PostCard widget.
              // We pass all the necessary data from the PostModel into the PostCard.
              return PostCard(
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
              );
            }, childCount: posts.length));
          },
        ),
      ],
    );
  }
}

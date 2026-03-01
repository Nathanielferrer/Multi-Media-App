import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// This is a custom widget for displaying the circular story icons at the top of the feed.
// It is a StatelessWidget because its appearance is determined entirely by the data it is given,
// and it does not manage any of its own internal state.
class StoryBubble extends StatelessWidget {
  // The data required to build the widget.
  final String name;       // The name of the user, displayed below the circle.
  final String imageUrl;   // The URL for the user's avatar image.
  final bool isOwn;        // A flag to determine if this is the current user's own story bubble.
  final bool hasStory;     // A flag to determine if the story ring should be colored (unviewed) or grey (viewed).

  const StoryBubble({
    super.key,
    required this.name,
    required this.imageUrl,
    this.isOwn = false,
    this.hasStory = true,
  });

  @override
  Widget build(BuildContext context) {
    // The main build method decides which style of bubble to show.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          // If it's the user's own story, we show a special version with a '+' icon.
          if (isOwn)
            _buildOwnStory()
          else
            // Otherwise, we show the standard story ring.
            _buildStoryRing(),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // This helper method builds the special "Your Story" bubble with a plus icon.
  Widget _buildOwnStory() {
    return Stack(
      clipBehavior: Clip.none, // Allows the plus icon to sit on top of the border.
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.card,
            border: Border.all(color: AppTheme.divider, width: 2),
          ),
          // The ClipOval ensures the image is perfectly circular.
          child: ClipOval(
            child: imageUrl.startsWith('http')
              ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.person, color: AppTheme.textSecondary))
              : Image.asset(imageUrl, fit: BoxFit.cover),
          ),
        ),
        // This is the small '+' button at the bottom right.
        Positioned(
          bottom: -2,
          right: -2,
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: AppTheme.accent,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, size: 16, color: Colors.black),
          ),
        ),
      ],
    );
  }

  // This helper method builds the standard story bubble with a colored ring.
  Widget _buildStoryRing() {
    // The outer container is the colored ring.
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // The gradient is only shown if `hasStory` is true.
        gradient: hasStory
            ? const LinearGradient(
                colors: [AppTheme.accent, AppTheme.accentPink],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        // If there's no story, we just show a plain grey color.
        color: hasStory ? null : AppTheme.divider,
      ),
      padding: const EdgeInsets.all(2.5), // This padding creates the thickness of the ring.
      child: Container(
        // This inner container provides a small white border between the ring and the avatar.
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.bg,
        ),
        padding: const EdgeInsets.all(2),
        child: ClipOval(
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            // The errorBuilder provides a fallback icon if the image fails to load.
            errorBuilder: (_, __, ___) =>
            const Icon(Icons.person, color: AppTheme.textSecondary),
          ),
        ),
      ),
    );
  }
}

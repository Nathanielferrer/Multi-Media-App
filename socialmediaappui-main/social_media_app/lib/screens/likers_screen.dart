import 'package:flutter/material.dart';
import 'package:social_media_app/theme/app_theme.dart';

class LikersScreen extends StatelessWidget {
  final List<String> userIds;

  const LikersScreen({super.key, required this.userIds});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text('${userIds.length} Likes'),
        backgroundColor: AppTheme.bg,
        elevation: 0,
      ),
      body: ListView.builder(
        itemCount: userIds.length,
        itemBuilder: (context, index) {
          // In a real app, you would use this userId to fetch
          // the user's name and profile picture from a 'users' collection.
          final userId = userIds[index];

          return ListTile(
            leading: const CircleAvatar(
              backgroundImage: AssetImage('assets/images/profile.webp'),
            ),
            title: Text(
              'A user', // Placeholder name
              style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              userId, // Displaying the ID for now
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      ),
    );
  }
}

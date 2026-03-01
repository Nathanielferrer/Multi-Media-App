import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app/models/post_model.dart';
import 'package:social_media_app/services/firebase_service.dart';
import 'package:social_media_app/theme/app_theme.dart';
import 'package:social_media_app/screens/post_view_screen.dart';

// This screen displays the profile of the currently logged-in user.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  User? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Safely loads the current user's data when the screen is first built.
  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 200));
    final user = await _firebaseService.getCurrentUser();
    if (mounted) {
      setState(() {
        _user = user;
        _isLoading = false;
      });
    }
  }

  // Updates the user's profile information in Firebase Auth.
  Future<void> _updateProfile(String name, String avatarUrl) async {
    // ... (update logic as previously defined)
  }

  // Shows the dialog for editing the profile.
  void _showEditProfileDialog() {
     // ... (dialog logic as previously defined)
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _user == null) {
      return const Scaffold(backgroundColor: AppTheme.bg, body: Center(child: CircularProgressIndicator()));
    }

    // The entire screen is wrapped in a StreamBuilder that listens to the stream of ALL posts.
    // This is efficient because we only need to fetch the data from the database once.
    return StreamBuilder<List<PostModel>>(
      stream: _firebaseService.getPosts(),
      builder: (context, snapshot) {
        // Once the data arrives, we filter it into two separate lists.
        final allPosts = snapshot.data ?? [];
        
        // List 1: Posts created BY the current user.
        final userPosts = allPosts.where((post) => post.userId == _user!.uid).toList();
        
        // List 2: Posts LIKED BY the current user.
        final likedPosts = allPosts.where((post) => post.likedBy.contains(_user!.uid)).toList();

        // The main UI is a NestedScrollView, which allows the app bar to collapse as you scroll.
        return DefaultTabController(
          length: 2,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  backgroundColor: AppTheme.bg,
                  expandedHeight: 220,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: _buildProfileHeader(userPosts.length), // We pass the count of user's posts.
                  ),
                  actions: [
                    IconButton(tooltip: "Edit Profile", icon: const Icon(Icons.edit_outlined), onPressed: _showEditProfileDialog),
                    IconButton(tooltip: "Logout", icon: const Icon(Icons.logout), onPressed: () => _firebaseService.signOut()),
                  ],
                  // The TabBar controls which list of posts is shown below.
                  bottom: const TabBar(
                    indicatorColor: AppTheme.accent,
                    tabs: [
                      Tab(icon: Icon(Icons.grid_on)),       // Tab for 'Your Posts'
                      Tab(icon: Icon(Icons.favorite_border)), // Tab for 'Liked Posts'
                    ],
                  ),
                ),
              ];
            },
            // The TabBarView displays the content for the selected tab.
            body: TabBarView(
              children: [
                // The first tab view shows the grid of the user's own posts.
                _buildPostsGrid(snapshot, userPosts, isOwnPosts: true),
                // The second tab view shows the grid of the user's liked posts.
                _buildPostsGrid(snapshot, likedPosts, isOwnPosts: false),
              ],
            ),
          ),
        );
      },
    );
  }

  // This helper widget builds the profile header.
  Widget _buildProfileHeader(int postCount) {
    // ... (header UI code)
    return Container();
  }

  // This helper widget builds the statistics columns (Posts, Followers, etc.).
  Column _buildStatColumn(String label, String value) {
    // ... (stat column UI code)
    return Column();
  }

  // This is the reusable widget that builds the grid of posts.
  // It can display either the user's own posts or their liked posts.
  Widget _buildPostsGrid(AsyncSnapshot<List<PostModel>> snapshot, List<PostModel> posts, {required bool isOwnPosts}) {
    if (snapshot.connectionState == ConnectionState.waiting && posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (posts.isEmpty) {
      return Center(child: Text(isOwnPosts ? 'You have not created any posts yet.' : 'You have not liked any posts yet.'));
    }

    // A standard GridView to display the images in a 3-column layout.
    return GridView.builder(
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return GestureDetector(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PostViewScreen(post: post))),
          child: Image.network(post.imageUrl, fit: BoxFit.cover, errorBuilder: (c,o,s) => Container(color: AppTheme.surface,)),
        );
      },
    );
  }
}

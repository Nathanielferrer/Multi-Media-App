import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/firebase_options.dart';
import 'package:social_media_app/models/comment_model.dart';
import 'package:social_media_app/models/user_model.dart';
import '../models/post_model.dart';
import '../models/story_model.dart';

// This class acts as a central hub for all interactions with Firebase services.
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // --- AUTH METHODS ---
  Future<User?> getCurrentUser() async {
    return _auth.currentUser;
  }

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- USER PROFILE METHODS ---
  Future<void> createUserDocument(User user, String username, String avatarUrl) async {
    final userDoc = _firestore.collection('users').doc(user.uid);
    final newUser = UserModel(id: user.uid, username: username, email: user.email!, avatarUrl: avatarUrl);
    await userDoc.set(newUser.toMap());
  }

  Stream<UserModel> getUserProfile(String userId) {
    return _firestore.collection('users').doc(userId).snapshots().map((doc) => UserModel.fromFirestore(doc));
  }

  Future<void> followUser(String currentUserId, String targetUserId) async {
    await _firestore.collection('users').doc(currentUserId).update({'following': FieldValue.arrayUnion([targetUserId])});
    await _firestore.collection('users').doc(targetUserId).update({'followers': FieldValue.arrayUnion([currentUserId])});
  }

  Future<void> unfollowUser(String currentUserId, String targetUserId) async {
    await _firestore.collection('users').doc(currentUserId).update({'following': FieldValue.arrayRemove([targetUserId])});
    await _firestore.collection('users').doc(targetUserId).update({'followers': FieldValue.arrayRemove([currentUserId])});
  }

  // --- DATA FETCHING METHODS ---

  // This function returns a real-time STREAM of posts.
  // A Stream is like a pipe: whenever a post is added, edited, or deleted in the
  // 'posts' collection, Firestore automatically sends the updated list through the pipe.
  Stream<List<PostModel>> getPosts() {
    return _firestore
        .collection('posts')
        .orderBy('timestamp', descending: true) // We get the newest posts first.
        .snapshots() //  .snapshots() method. Whenever a post is added, edited, or deleted in the database, Firestore automatically sends the new, updated list through this pipe."
        .map((snapshot) { // The .map function transforms the raw data from Firebase.
      // It takes each document and converts it into a clean PostModel object.
      return snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
    });
  }

  // This function works exactly like getPosts(), but for the 'stories' collection.
  // It also includes a `where` clause to only fetch stories from the last 24 hours.
  Stream<List<StoryModel>> getStories() {
    return _firestore
        .collection('stories')
        .where('timestamp', isGreaterThan: Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 24))))
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => StoryModel.fromFirestore(doc)).toList();
    });
  }

  // --- DATA CREATION/DELETION METHODS ---

  Future<void> addPost(PostModel post) async {
    await _firestore.collection('posts').doc(post.id).set(post.toMap());
  }

  Future<void> deletePost(String postId) async {
    await _firestore.collection('posts').doc(postId).delete();
  }

  Future<void> likePost(String postId, String userId) async {
    final postRef = _firestore.collection('posts').doc(postId);
    await _firestore.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(postRef);
      if (!snapshot.exists) return;
      List<String> likedBy = List<String>.from(snapshot['likedBy'] ?? []);
      likedBy.contains(userId) ? likedBy.remove(userId) : likedBy.add(userId);
      transaction.update(postRef, {'likedBy': likedBy, 'likes': likedBy.length});
    });
  }

  Future<void> addComment(String postId, CommentModel comment) async {
    await _firestore.collection('posts').doc(postId).collection('comments').add(comment.toMap());
  }

  Stream<List<CommentModel>> getComments(String postId) {
    return _firestore.collection('posts').doc(postId).collection('comments').orderBy('timestamp', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => CommentModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> addStory(StoryModel story) async {
    await _firestore.collection('stories').doc(story.id).set(story.toMap());
  }

  Future<void> deleteStory(String storyId) async {
    await _firestore.collection('stories').doc(storyId).delete();
  }
}

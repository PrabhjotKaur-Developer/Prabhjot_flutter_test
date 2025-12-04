import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';

class PostsCache {
  static const String _cacheKey = 'cached_posts';
  static const String _cacheTimeKey = 'cache_timestamp';
  static const Duration _cacheValidDuration = Duration(hours: 24);

  Future<void> cachePosts(List<Post> posts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final postsJson = posts.map((post) => post.toJson()).toList();
      await prefs.setString(_cacheKey, json.encode(postsJson));
      await prefs.setInt(_cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Cache save error: $e');
    }
  }

  Future<List<Post>?> getCachedPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_cacheKey);
      final cacheTime = prefs.getInt(_cacheTimeKey);

      if (cachedData == null || cacheTime == null) return null;

      final cacheAge = DateTime.now().millisecondsSinceEpoch - cacheTime;

      if (cacheAge > _cacheValidDuration.inMilliseconds) {
        await clearCache();
        return null;
      }

      final List<dynamic> jsonList = json.decode(cachedData);
      return jsonList.map((json) => Post.fromJson(json)).toList();
    } catch (e) {
      print('Cache read error: $e');
      return null;
    }
  }

  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      await prefs.remove(_cacheTimeKey);
    } catch (e) {
      print('Cache clear error: $e');
    }
  }

  Future<bool> isCacheValid() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheTime = prefs.getInt(_cacheTimeKey);

      if (cacheTime == null) return false;

      final cacheAge = DateTime.now().millisecondsSinceEpoch - cacheTime;
      return cacheAge <= _cacheValidDuration.inMilliseconds;
    } catch (e) {
      return false;
    }
  }
}
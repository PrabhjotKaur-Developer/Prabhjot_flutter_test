import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';
import '../cache/posts_cache.dart';

class PostsRepository {
  final String baseUrl = "https://jsonplaceholder.typicode.com";
  final int postsPerPage = 20;

  PostsCache cache = PostsCache();

  Future<List<Post>> fetchPosts(int page, {bool forceRefresh = false}) async {
    print("Fetching page: $page");

    if (page == 1 && !forceRefresh) {
      var cachedData = await cache.getCachedPosts();
      if (cachedData != null && cachedData.isNotEmpty) {
        print("Loaded posts from cache");
        return cachedData;
      }
    }

    try {
      var url = "$baseUrl/posts?_page=$page&_limit=$postsPerPage";
      var response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);

        List<Post> posts = [];
        for (var item in jsonData) {
          posts.add(Post.fromJson(item));
        }

        if (page == 1) {
          await cache.cachePosts(posts);
          print("Posts cached!");
        }

        return posts;
      } else {
        print("Failed to load posts: ${response.statusCode}");
        throw Exception("API error");
      }
    } catch (e) {
      print("Error while calling API: $e");
      if (page == 1) {
        var cachedData = await cache.getCachedPosts();
        if (cachedData != null && cachedData.isNotEmpty) {
          print("Returning cached posts after network failure");
          return cachedData;
        }
      }

      throw Exception("Network error");
    }
  }

  Future<void> clearCache() async {
    await cache.clearCache();
  }
}

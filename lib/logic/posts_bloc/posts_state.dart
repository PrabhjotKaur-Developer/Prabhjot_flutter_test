import 'package:equatable/equatable.dart';
import '../../data/models/post_model.dart';

abstract class PostsState extends Equatable {
  const PostsState();

  @override
  List<Object> get props => [];
}

class PostsInitial extends PostsState {}

class PostsLoading extends PostsState {}

class PostsLoaded extends PostsState {
  final List<Post> posts;
  final List<Post> allPosts;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;

  const PostsLoaded({
    required this.posts,
    required this.allPosts,
    required this.hasMore,
    this.isLoadingMore = false,
    this.searchQuery = '',
  });

  PostsLoaded copyWith({
    List<Post>? posts,
    List<Post>? allPosts,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
  }) {
    return PostsLoaded(
      posts: posts ?? this.posts,
      allPosts: allPosts ?? this.allPosts,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object> get props => [posts, allPosts, hasMore, isLoadingMore, searchQuery];
}

class PostsError extends PostsState {
  final String message;

  const PostsError(this.message);

  @override
  List<Object> get props => [message];
}
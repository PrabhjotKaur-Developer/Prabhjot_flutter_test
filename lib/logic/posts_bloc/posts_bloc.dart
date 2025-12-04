import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/post_model.dart';
import '../../data/repositories/posts_repository.dart';
import 'posts_event.dart';
import 'posts_state.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  final PostsRepository repository;
  int currentPage = 1;
  bool isLoadingMore = false;

  PostsBloc({required this.repository}) : super(PostsInitial()) {
    on<LoadInitialPosts>(_loadInitial);
    on<LoadMorePosts>(_loadMore);
    on<RefreshPosts>(_refresh);
    on<SearchPosts>(_search);
  }

  Future<void> _loadInitial(
      LoadInitialPosts event,
      Emitter<PostsState> emit,
      ) async {
    emit(PostsLoading());

    try {
      currentPage = 1;
      final posts = await repository.fetchPosts(currentPage);

      emit(PostsLoaded(
        posts: posts,
        allPosts: posts,
        hasMore: posts.length == 20,
        isLoadingMore: false,
        searchQuery: "",
      ));
    } catch (e) {
      emit(PostsError(e.toString()));
    }
  }

  Future<void> _loadMore(LoadMorePosts event, Emitter<PostsState> emit) async {
    final stateNow = state;

    if (stateNow is! PostsLoaded) return;
    if (!stateNow.hasMore) return;
    if (stateNow.searchQuery.isNotEmpty) return;
    if (isLoadingMore) return;

    isLoadingMore = true;

    emit(PostsLoaded(posts: stateNow.posts, allPosts: stateNow.allPosts, hasMore: stateNow.hasMore,
      isLoadingMore: true,
      searchQuery: stateNow.searchQuery,
    ));

    try {
      currentPage++;
      final newPosts = await repository.fetchPosts(currentPage);

      final updatedPosts = List<Post>.from(stateNow.posts);
      updatedPosts.addAll(newPosts);

      final updatedAllPosts = List<Post>.from(stateNow.allPosts);
      updatedAllPosts.addAll(newPosts);

      emit(PostsLoaded(
        posts: updatedPosts,
        allPosts: updatedAllPosts,
        hasMore: newPosts.length == 20,
        isLoadingMore: false,
        searchQuery: stateNow.searchQuery,
      ));
    } catch (e) {
      emit(PostsLoaded(
        posts: stateNow.posts,
        allPosts: stateNow.allPosts,
        hasMore: stateNow.hasMore,
        isLoadingMore: false,
        searchQuery: stateNow.searchQuery,
      ));
    }

    isLoadingMore = false;
  }

  Future<void> _refresh(
      RefreshPosts event,
      Emitter<PostsState> emit,
      ) async {
    try {
      currentPage = 1;
      final posts = await repository.fetchPosts(currentPage);

      emit(PostsLoaded(
        posts: posts,
        allPosts: posts,
        hasMore: posts.length == 20,
        isLoadingMore: false,
        searchQuery: "",
      ));
    } catch (e) {
      emit(PostsError(e.toString()));
    }
  }

  void _search(
      SearchPosts event,
      Emitter<PostsState> emit,
      ) {
    final stateNow = state;
    if (stateNow is! PostsLoaded) return;

    final query = event.query.trim().toLowerCase();

    if (query.isEmpty) {
      emit(PostsLoaded(
        posts: stateNow.allPosts,
        allPosts: stateNow.allPosts,
        hasMore: stateNow.hasMore,
        isLoadingMore: false,
        searchQuery: "",
      ));
      return;
    }

    final results = stateNow.allPosts.where((post) {
      return post.title.toLowerCase().contains(query) || post.body.toLowerCase().contains(query);
    }).toList();

    emit(PostsLoaded(
      posts: results,
      allPosts: stateNow.allPosts,
      hasMore: stateNow.hasMore,
      isLoadingMore: false,
      searchQuery: query,
    ));
  }
}

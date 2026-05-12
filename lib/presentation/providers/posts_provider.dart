import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import 'init_providers.dart';

class PostsListState {
  final bool isLoading;
  final List<Post> posts;
  final String? error;

  const PostsListState({
    this.isLoading = true,
    this.posts = const [],
    this.error,
  });

  PostsListState copyWith({
    bool? isLoading,
    List<Post>? posts,
    String? error,
  }) {
    return PostsListState(
      isLoading: isLoading ?? this.isLoading,
      posts: posts ?? this.posts,
      error: error,
    );
  }
}

class PostsListNotifier extends StateNotifier<PostsListState> {
  final PostRepository _repo;

  PostsListNotifier(this._repo) : super(const PostsListState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final posts = await _repo.getAll();
      state = state.copyWith(isLoading: false, posts: posts);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> create(Post post) async {
    await _repo.create(post);
    await load();
  }

  Future<void> update(Post post) async {
    await _repo.update(post);
    await load();
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    await load();
  }
}

final postsListProvider =
    StateNotifierProvider<PostsListNotifier, PostsListState>((ref) {
  return PostsListNotifier(ref.watch(postRepositoryProvider));
});

final availableDutyRolesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(postRepositoryProvider);
  return repo.getAllPositionNames();
});

import '../entities/post.dart';

abstract class PostRepository {
  Future<List<Post>> getAll();

  Future<Post?> getById(int id);

  Future<Post> create(Post post);

  Future<Post> update(Post post);

  Future<void> delete(int id);

  Future<List<Post>> getRequired();

  Future<List<String>> getAllPositionNames();
}
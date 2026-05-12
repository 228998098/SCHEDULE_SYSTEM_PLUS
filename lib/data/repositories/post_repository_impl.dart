import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/database_helper.dart';
import '../models/post_model.dart';

class PostRepositoryImpl implements PostRepository {
  final DatabaseHelper _db;

  PostRepositoryImpl(this._db);

  @override
  Future<List<Post>> getAll() async {
    final rows = await _db.query('posts', orderBy: 'name');
    return rows.map((row) => PostModel.fromMap(row)).toList();
  }

  @override
  Future<Post?> getById(int id) async {
    final row = await _db.querySingle('posts', where: 'id = ?', whereArgs: [id]);
    if (row == null) return null;
    return PostModel.fromMap(row);
  }

  @override
  Future<Post> create(Post post) async {
    final map = PostModel.toMap(post);
    map.remove('id');
    final id = await _db.insert('posts', map);
    return post.copyWith(id: id);
  }

  @override
  Future<Post> update(Post post) async {
    final map = PostModel.toMap(post);
    map['updated_at'] = DateTime.now().toIso8601String();
    await _db.update('posts', map, 'id = ?', [post.id]);
    return post;
  }

  @override
  Future<void> delete(int id) async {
    await _db.delete('posts', 'id = ?', [id]);
  }

  @override
  Future<List<Post>> getRequired() async {
    final rows = await _db.query(
      'posts',
      where: 'is_required = ?',
      whereArgs: [1],
      orderBy: 'name',
    );
    return rows.map((row) => PostModel.fromMap(row)).toList();
  }

  @override
  Future<List<String>> getAllPositionNames() async {
    final posts = await getAll();
    final names = <String>{};
    for (final post in posts) {
      for (final pos in post.positions) {
        if (pos.name.trim().isNotEmpty) {
          names.add(pos.name.trim());
        }
      }
    }
    return names.toList()..sort();
  }
}
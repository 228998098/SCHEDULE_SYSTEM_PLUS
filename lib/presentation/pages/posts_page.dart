import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/enums.dart';
import '../providers/posts_provider.dart';
import '../widgets/post_form.dart';
import '../widgets/skeleton_loader.dart';

enum _RequiredFilter { all, required, optional }

class PostsPage extends ConsumerStatefulWidget {
  const PostsPage({super.key});

  @override
  ConsumerState<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends ConsumerState<PostsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _RequiredFilter _requiredFilter = _RequiredFilter.all;

  List<Post> _filterPosts(List<Post> posts) {
    return posts.where((p) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final nameMatch = p.name.toLowerCase().contains(q);
        final positionMatch = p.positions.any((pos) => pos.name.toLowerCase().contains(q));
        if (!nameMatch && !positionMatch) return false;
      }
      switch (_requiredFilter) {
        case _RequiredFilter.all:
          break;
        case _RequiredFilter.required:
          if (!p.isRequired) return false;
        case _RequiredFilter.optional:
          if (p.isRequired) return false;
      }
      return true;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(postsListProvider);
    final notifier = ref.read(postsListProvider.notifier);
    final filteredPosts = _filterPosts(state.posts);

    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('哨位管理', style: AppTextStyles.h1),
              const Spacer(),
              SizedBox(
                width: 200,
                height: 36,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: '搜索哨位名称或定位...',
                    hintStyle: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textHint,
                    ),
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingSm,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  style: AppTextStyles.bodySmall,
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              SizedBox(
                height: 36,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<_RequiredFilter>(
                    value: _requiredFilter,
                    isDense: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingSm,
                    ),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: _RequiredFilter.all,
                        child: Text('全部'),
                      ),
                      DropdownMenuItem(
                        value: _RequiredFilter.required,
                        child: Text('必设'),
                      ),
                      DropdownMenuItem(
                        value: _RequiredFilter.optional,
                        child: Text('非必设'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _requiredFilter = v);
                    },
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              FilledButton.icon(
                onPressed: () => _showPostDialog(context, null, notifier),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('添加哨位'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Expanded(
            child: state.isLoading
                ? const SkeletonList(itemCount: 5)
                : state.error != null
                    ? _errorWidget(state.error!)
                    : _buildPostsList(filteredPosts, state, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList(List<Post> posts, PostsListState state, PostsListNotifier notifier) {
    final isFiltered = _searchQuery.isNotEmpty || _requiredFilter != _RequiredFilter.all;

    if (posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.security_rounded,
                size: 48, color: AppColors.textHint.withValues(alpha: 0.4)),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              isFiltered ? '无匹配哨位' : '暂无哨位数据',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
            ),
            if (isFiltered) ...[
              const SizedBox(height: AppConstants.spacingSm),
              TextButton(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                    _requiredFilter = _RequiredFilter.all;
                  });
                },
                child: const Text('清除筛选'),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: posts.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppConstants.spacingSm),
      itemBuilder: (context, index) {
        final p = posts[index];
        return _PostListTile(
          post: p,
          onEdit: () => _showPostDialog(context, p, notifier),
          onDelete: () => _confirmDelete(context, p, notifier),
        );
      },
    );
  }

  void _showPostDialog(
    BuildContext context,
    Post? post,
    PostsListNotifier notifier,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post != null ? '编辑哨位' : '添加哨位',
                  style: AppTextStyles.h3,
                ),
                const SizedBox(height: AppConstants.spacingLg),
                Expanded(
                  child: PostForm(
                    initial: post,
                    onSave: (p) {
                      if (post != null) {
                        notifier.update(p);
                      } else {
                        notifier.create(p);
                      }
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Post p, PostsListNotifier notifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除哨位「${p.name}」吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (p.id != null) notifier.delete(p.id!);
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  Widget _errorWidget(String error) {
    return Center(
      child: Text(error, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
    );
  }
}

class _PostListTile extends StatelessWidget {
  final Post post;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PostListTile({
    required this.post,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.security_rounded,
                color: AppColors.info, size: 20),
          ),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(post.name, style: AppTextStyles.labelLarge),
                    const SizedBox(width: AppConstants.spacingSm),
                    if (post.isRequired)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusSm),
                        ),
                        child: Text(
                          '必设',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.warning,
                            fontSize: 9,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingXs),
                Text(
                  '${post.matchMode.label} · 需${post.requiredPersonnel}人 · ${post.shiftConfigMode.label}',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, size: 18),
                onPressed: onEdit,
                color: AppColors.textSecondary,
                tooltip: '编辑',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                onPressed: onDelete,
                color: AppColors.error.withValues(alpha: 0.7),
                tooltip: '删除',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/colors.dart';
import '../../core/di/injection.dart';
import '../../data/datasources/bangumi_api_service.dart';
import '../../data/models/collection_model.dart';

/// Library page showing user's anime collections
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Demo username - in real app, this would come from auth
  final String _username = 'demo';

  final List<CollectionStatus> _tabs = [
    CollectionStatus.watch,
    CollectionStatus.wish,
    CollectionStatus.watched,
  ];

  final List<String> _tabLabels = ['在看', '想看', '看完'];

  Map<CollectionStatus, List<UserCollection>> _collections = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _loadCollections();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCollections() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = getIt<BangumiApiService>();
      final collections = <CollectionStatus, List<UserCollection>>{};

      for (final status in _tabs) {
        try {
          final list = await api.getUserCollections(
            _username,
            status: status.value,
          );
          collections[status] = list;
        } catch (e) {
          // If API fails, use empty list
          collections[status] = [];
        }
      }

      setState(() {
        _collections = collections;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('我的片单'),
        backgroundColor: AppColors.background,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: List.generate(
            _tabs.length,
            (index) => Tab(text: _tabLabels[index]),
          ),
        ),
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    return TabBarView(
      controller: _tabController,
      children: List.generate(
        _tabs.length,
        (index) => _buildCollectionList(_tabs[index]),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: AppColors.shimmerBase,
          highlightColor: AppColors.shimmerHighlight,
          child: Container(
            height: 100,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            '加载失败',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            _error ?? '请先登录 Bangumi 账号',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadCollections,
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionList(CollectionStatus status) {
    final collections = _collections[status] ?? [];

    if (collections.isEmpty) {
      return _buildEmptyState(status);
    }

    return RefreshIndicator(
      onRefresh: _loadCollections,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: collections.length,
        itemBuilder: (context, index) {
          return _buildCollectionCard(collections[index]);
        },
      ),
    );
  }

  Widget _buildEmptyState(CollectionStatus status) {
    String message;
    switch (status) {
      case CollectionStatus.watch:
        message = '还没有在看的番剧';
      case CollectionStatus.wish:
        message = '还没有想看的番剧';
      case CollectionStatus.watched:
        message = '还没有看完的番剧';
      default:
        message = '暂无内容';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.video_library_outlined,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            '去发现页搜索番剧添加到片单',
            style: TextStyle(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.goNamed('discover'),
            child: const Text('发现番剧'),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionCard(UserCollection collection) {
    final api = getIt<BangumiApiService>();
    final imageUrl = collection.subject.mediumImage ??
        api.getSubjectImageUrl(collection.subject.id);

    return GestureDetector(
      onTap: () => context.push('/anime/${collection.subject.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: 60,
                height: 80,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 60,
                  height: 80,
                  color: AppColors.surfaceLight,
                ),
                errorWidget: (context, url, error) => Container(
                  width: 60,
                  height: 80,
                  color: AppColors.surfaceLight,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    collection.subject.displayName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Progress
                  if (collection.status == CollectionStatus.watch &&
                      collection.epStatus != null &&
                      collection.totalEps != null) ...[
                    Row(
                      children: [
                        Text(
                          '第 ${collection.epStatus} / ${collection.totalEps} 话',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${(collection.progress * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: collection.progress,
                      backgroundColor: AppColors.surfaceLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ] else ...[
                    Text(
                      _getStatusLabel(collection.status),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Action buttons
            if (collection.status == CollectionStatus.watch)
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add),
                    color: AppColors.primary,
                    onPressed: () {
                      // Increment episode
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(CollectionStatus status) {
    switch (status) {
      case CollectionStatus.watch:
        return '在看';
      case CollectionStatus.wish:
        return '想看';
      case CollectionStatus.watched:
        return '看完';
      case CollectionStatus.dropped:
        return '抛弃';
      case CollectionStatus.onHold:
        return '搁置';
    }
  }
}

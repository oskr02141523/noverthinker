import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../providers/player_profile_provider.dart';
import '../providers/watchlist_provider.dart';
import '../../domain/entities/player.dart';
import '../../domain/entities/analytics.dart';

class PlayerProfilePage extends ConsumerStatefulWidget {
  final String playerId;

  const PlayerProfilePage({
    Key? key,
    required this.playerId,
  }) : super(key: key);

  @override
  ConsumerState<PlayerProfilePage> createState() => _PlayerProfilePageState();
}

class _PlayerProfilePageState extends ConsumerState<PlayerProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Load player data
    Future.microtask(() {
      ref.read(playerProfileProvider.notifier).loadPlayer(widget.playerId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Helper function to convert WorkRateLevel enum to string
  String _workRateLevelToString(WorkRateLevel level) {
    switch (level) {
      case WorkRateLevel.elite:
        return 'ELITE';
      case WorkRateLevel.high:
        return 'HIGH';
      case WorkRateLevel.medium:
        return 'MEDIUM';
      case WorkRateLevel.low:
        return 'LOW';
    }
  }

  // Helper function to convert RiskLevel enum to string
  String _riskLevelToString(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return 'LOW';
      case RiskLevel.medium:
        return 'MEDIUM';
      case RiskLevel.high:
        return 'HIGH';
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(playerProfileProvider);
    final watchlistState = ref.watch(watchlistProvider);

    // Loading State
    if (profileState.isLoading && profileState.player == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Player Profile')),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    // Error State
    if (profileState.errorMessage != null && profileState.player == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Player Profile')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text('Error loading player', style: AppTextStyles.h4),
              const SizedBox(height: 8),
              Text(
                profileState.errorMessage ?? 'Unknown error',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  ref.read(playerProfileProvider.notifier).loadPlayer(widget.playerId);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Check if player exists
    if (profileState.player == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Player Profile')),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final player = profileState.player!;
    final isInWatchlist = watchlistState.isInWatchlist(player.playerId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Hero Header
          _buildSliverAppBar(player, isInWatchlist),
          
          // Tabs
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabBarDelegate(
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Attributes'),
                  Tab(text: 'Analytics'),
                ],
              ),
            ),
          ),
          
          // Tab Content
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(player),
                _buildAttributesTab(player),
                _buildAnalyticsTab(profileState),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Sliver AppBar with Hero Image
  Widget _buildSliverAppBar(Player player, bool isInWatchlist) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.surface,
      actions: [
        // Watchlist Button
        IconButton(
          onPressed: () async {
            final notifier = ref.read(watchlistProvider.notifier);
            final success = await notifier.toggleWatchlist(player.playerId);
            
            if (success && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isInWatchlist
                        ? 'Removed from watchlist'
                        : 'Added to watchlist',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          icon: Icon(
            isInWatchlist ? Icons.bookmark : Icons.bookmark_border,
            color: isInWatchlist ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background Gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.surfaceVariant,
                    AppColors.background,
                  ],
                ),
              ),
            ),
            
            // Player Info
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  // Player Photo
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary,
                        width: 3,
                      ),
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: player.profilePicture,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.surfaceVariant,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.surfaceVariant,
                          child: const Icon(
                            Icons.person,
                            size: 60,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Player Name
                  Text(
                    player.fullName,
                    style: AppTextStyles.h2,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Club + Position
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.getPositionColor(player.position),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          player.position,
                          style: AppTextStyles.positionBadge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${player.club} • ${player.age}y',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // NovaScore Badge (top right of photo)
            Positioned(
              bottom: 140,
              right: MediaQuery.of(context).size.width / 2 - 80,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.getNovaScoreColor(player.novaScore),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      player.novaScore.toStringAsFixed(1),
                      style: AppTextStyles.novaScoreSmall.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'NS',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Overview Tab
  Widget _buildOverviewTab(Player player) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Stats
          _buildQuickStatsCard(player),
          
          const SizedBox(height: 16),
          
          // Badges
          if (player.badges.isNotEmpty) ...[
            Text('Badges', style: AppTextStyles.h4),
            const SizedBox(height: 12),
            _buildBadgesSection(player),
            const SizedBox(height: 16),
          ],
          
          // Basic Info
          Text('Information', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          _buildInfoCard(player),
        ],
      ),
    );
  }

  /// Quick Stats Card
  Widget _buildQuickStatsCard(Player player) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatColumn('NovaScore', player.novaScore.toStringAsFixed(1)),
            _buildDivider(),
            _buildStatColumn('Matches', '${player.totalMatches}'),
            _buildDivider(),
            _buildStatColumn('Events', '${player.totalEvents}'),
            _buildDivider(),
            _buildStatColumn('Followers', '${player.followersCount}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.h3.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.divider,
    );
  }

  /// Badges Section
  Widget _buildBadgesSection(Player player) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: player.badges.map((badge) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary, width: 1),
          ),
          child: Text(
            badge,
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.primary,
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Info Card
  Widget _buildInfoCard(Player player) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow('Team', player.team),
            const Divider(),
            _buildInfoRow('Club', player.club),
            const Divider(),
            _buildInfoRow('Region', player.region),
            const Divider(),
            _buildInfoRow('Age', '${player.age} years'),
            const Divider(),
            _buildInfoRow('Discipline', '${player.disciplineScore}/100'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// Attributes Tab (FIFA-Style)
  Widget _buildAttributesTab(Player player) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Physical Attributes', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          _buildAttributesList([
            ('Pace', player.attributes.pace),
            ('Agility', player.attributes.agility),
            ('Strength', player.attributes.strength),
            ('Endurance', player.attributes.endurance),
          ]),
          
          const SizedBox(height: 24),
          
          Text('Position-Specific', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          _buildAttributesList(
            player.attributes.positionSpecific.entries
                .map((e) => (e.key, e.value))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAttributesList(List<(String, int)> attributes) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: attributes.map((attr) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildAttributeBar(attr.$1, attr.$2),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAttributeBar(String name, int value) {
    final color = AppColors.getNovaScoreColor(value.toDouble());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name.replaceAll('_', ' ').toUpperCase(),
              style: AppTextStyles.labelMedium,
            ),
            Text(
              '$value',
              style: AppTextStyles.labelLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 8,
            backgroundColor: AppColors.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  /// Analytics Tab
  Widget _buildAnalyticsTab(PlayerProfileState profileState) {
    if (profileState.isLoadingAnalytics) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (profileState.analytics == null) {
      return Center(
        child: Text(
          'Analytics not available',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final analytics = profileState.analytics!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Performance Panel
          Text('Performance Breakdown', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          _buildPerformancePanel(analytics),
          
          const SizedBox(height: 24),
          
          // Work Rate
          Text('Work Rate', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          _buildWorkRatePanel(analytics),
          
          const SizedBox(height: 24),
          
          // Risk (AGENT-ONLY)
          Text('Risk Assessment', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          _buildRiskPanel(analytics),
        ],
      ),
    );
  }

  Widget _buildPerformancePanel(PlayerAnalytics analytics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildPerformanceRow('Match', analytics.performancePanel.matchScore),
            const SizedBox(height: 12),
            _buildPerformanceRow('Tasks', analytics.performancePanel.taskScore),
            const SizedBox(height: 12),
            _buildPerformanceRow('Videos', analytics.performancePanel.videoScore),
            const SizedBox(height: 12),
            _buildPerformanceRow('Physical', analytics.performancePanel.physicalScore),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceRow(String label, double score) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Text(
          score.toStringAsFixed(1),
          style: AppTextStyles.h5.copyWith(
            color: AppColors.getNovaScoreColor(score),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkRatePanel(PlayerAnalytics analytics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Level', style: AppTextStyles.bodyMedium),
                Text(
                  _workRateLevelToString(analytics.workRatePanel.level),
                  style: AppTextStyles.h5.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Score', style: AppTextStyles.bodyMedium),
                Text(
                  '${analytics.workRatePanel.score}/100',
                  style: AppTextStyles.h5,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskPanel(PlayerAnalytics analytics) {
    return Card(
      color: analytics.riskPanel.overallRisk == RiskLevel.low
          ? AppColors.success.withOpacity(0.1)
          : analytics.riskPanel.overallRisk == RiskLevel.medium
              ? AppColors.warning.withOpacity(0.1)
              : AppColors.error.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Overall Risk', style: AppTextStyles.bodyMedium),
                Text(
                  _riskLevelToString(analytics.riskPanel.overallRisk),
                  style: AppTextStyles.h5.copyWith(
                    color: analytics.riskPanel.overallRisk == RiskLevel.low
                        ? AppColors.success
                        : analytics.riskPanel.overallRisk == RiskLevel.medium
                            ? AppColors.warning
                            : AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Risk Index', style: AppTextStyles.bodyMedium),
                Text(
                  '${analytics.riskPanel.riskIndex}/8',
                  style: AppTextStyles.h5,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Sliver Tab Bar Delegate
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.surface,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
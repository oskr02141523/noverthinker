import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noverthinker/core/constants/app_colors.dart';
import 'package:noverthinker/core/constants/app_text_styles.dart';
import '../providers/radar_provider.dart';
import '../widgets/player_card.dart';
import 'player_profile_page.dart';

class AgentDashboardPage extends ConsumerStatefulWidget {
  const AgentDashboardPage({Key? key}) : super(key: key);

  @override
  ConsumerState<AgentDashboardPage> createState() =>
      _AgentDashboardPageState();
}

class _AgentDashboardPageState extends ConsumerState<AgentDashboardPage> {
  String? _selectedPosition;
  String _sortBy = 'nova_score';

  // Position options
  final List<String> _positions = [
    'All',
    'ST',
    'W',
    'CAM',
    'CM',
    'CB',
    'FB',
    'GK',
  ];

  // Sort options
  final Map<String, String> _sortOptions = {
    'nova_score': 'NovaScore',
    'trending': 'Trending',
    'recent_activity': 'Recent',
  };

  @override
  Widget build(BuildContext context) {
    final radarState = ref.watch(radarProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Filters Section
          _buildFiltersSection(),
          
          // Players List
          Expanded(
            child: _buildPlayersList(radarState),
          ),
        ],
      ),
    );
  }

  /// AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Row(
        children: [
          // Logo (Gold Star)
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'NT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text('Radar'),
        ],
      ),
      actions: [
        // Search Button
        IconButton(
          onPressed: () {
            // TODO: Navigate to Discover/Search page
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Search coming soon'),
                duration: Duration(seconds: 1),
              ),
            );
          },
          icon: const Icon(Icons.search),
        ),
        
        // Filter Button
        IconButton(
          onPressed: _showFilterBottomSheet,
          icon: const Icon(Icons.tune),
        ),
      ],
    );
  }

  /// Filters Section (Position Pills + Sort)
  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: Column(
        children: [
          // Position Pills
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _positions.length,
              itemBuilder: (context, index) {
                final position = _positions[index];
                final isAll = position == 'All';
                final isSelected = isAll
                    ? _selectedPosition == null
                    : _selectedPosition == position;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(position),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedPosition = isAll ? null : position;
                      });
                      ref.read(radarProvider.notifier).filterByPosition(
                            _selectedPosition,
                          );
                    },
                    backgroundColor: AppColors.surfaceVariant,
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    labelStyle: AppTextStyles.labelMedium.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Sort Options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  'Sort by:',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: _sortOptions.entries.map((entry) {
                      final isSelected = _sortBy == entry.key;
                      return ChoiceChip(
                        label: Text(entry.value),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _sortBy = entry.key;
                          });
                          ref.read(radarProvider.notifier).sortBy(entry.key);
                        },
                        backgroundColor: AppColors.surfaceVariant,
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        labelStyle: AppTextStyles.caption.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                        ),
                        side: BorderSide(
                          color:
                              isSelected ? AppColors.primary : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Players List
  Widget _buildPlayersList(RadarState radarState) {
    // Loading State
    if (radarState.isLoading && radarState.players.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    // Error State
    if (radarState.errorMessage != null && radarState.players.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading players',
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: 8),
            Text(
              radarState.errorMessage!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.read(radarProvider.notifier).loadPlayers();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Empty State
    if (radarState.players.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'No players found',
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    // Players List
    return RefreshIndicator(
      onRefresh: () => ref.read(radarProvider.notifier).loadPlayers(),
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: radarState.players.length,
        itemBuilder: (context, index) {
          final player = radarState.players[index];
          return PlayerCard(
            player: player,
            onTap: () {
              // Navigate to Player Profile
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PlayerProfilePage(
                    playerId: player.playerId,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Show Filter Bottom Sheet
  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Advanced Filters', style: AppTextStyles.h3),
              const SizedBox(height: 16),
              Text(
                'Coming soon: Age range, NovaScore range, Club filters',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
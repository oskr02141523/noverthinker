import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noverthinker/features/agent/domain/entities/player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../providers/watchlist_provider.dart';

/// Player Card Widget
/// Designed to be scannable in < 1 second
/// Key info: Photo, Name, Position, NovaScore, Club, Trend
class PlayerCard extends ConsumerWidget {
  final Player player;
  final VoidCallback onTap;

  const PlayerCard({
    Key? key,
    required this.player,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlistState = ref.watch(watchlistProvider);
    final isInWatchlist = watchlistState.isInWatchlist(player.playerId);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Player Photo + Position Badge
            _buildPhotoSection(),
            
            const SizedBox(width: 12),
            
            // Player Info (Name, Club, Stats)
            Expanded(
              child: _buildInfoSection(),
            ),
            
            const SizedBox(width: 8),
            
            // NovaScore + Trend
            _buildScoreSection(),
            
            const SizedBox(width: 8),
            
            // Watchlist Button
            _buildWatchlistButton(context, ref, isInWatchlist),
          ],
        ),
      ),
    );
  }

  /// Photo + Position Badge
  Widget _buildPhotoSection() {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        children: [
          // Player Photo
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: player.profilePicture,
              width: 60,
              height: 60,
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
                  color: AppColors.textSecondary,
                  size: 32,
                ),
              ),
            ),
          ),
          
          // Position Badge (bottom-right)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.getPositionColor(player.position),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                player.position,
                style: AppTextStyles.positionBadge.copyWith(fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Player Info Section - FIXED OVERFLOW
  Widget _buildInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Player Name
        Text(
          player.fullName,
          style: AppTextStyles.h5,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        
        const SizedBox(height: 4),
        
        // Club + Age
        Text(
          '${player.club} • ${player.age}y',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        
        const SizedBox(height: 6),
        
        // Key Stats Row - FIXED WITH FLEXIBLE
        Row(
          children: [
            // PAC stat
            Flexible(
              child: _buildStatPill(
                'PAC ${player.attributes.pace}',
                Colors.green.shade400,
              ),
            ),
            const SizedBox(width: 6),
            // AGI stat
            Flexible(
              child: _buildStatPill(
                'AGI ${player.attributes.agility}',
                Colors.blue.shade400,
              ),
            ),
            // Badge if available
            if (player.badges.isNotEmpty) ...[
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    player.badges.first,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// NovaScore Section
  Widget _buildScoreSection() {
    return SizedBox(
      width: 50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // NovaScore
          Text(
            player.novaScore.toStringAsFixed(1),
            style: AppTextStyles.novaScoreSmall.copyWith(
              color: AppColors.getNovaScoreColor(player.novaScore),
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
          
          const SizedBox(height: 2),
          
          // Label
          Text(
            'NOVA',
            style: AppTextStyles.caption.copyWith(
              fontSize: 9,
              color: AppColors.textTertiary,
              letterSpacing: 1,
            ),
          ),
          
          const SizedBox(height: 4),
          
          // Trend Indicator
          if (player.novaScoreTrend != 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: player.isTrendingUp
                    ? AppColors.success.withOpacity(0.2)
                    : AppColors.error.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    player.isTrendingUp
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    size: 10,
                    color: player.isTrendingUp
                        ? AppColors.success
                        : AppColors.error,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    player.novaScoreTrend.abs().toStringAsFixed(1),
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 9,
                      color: player.isTrendingUp
                          ? AppColors.success
                          : AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Watchlist Button
  Widget _buildWatchlistButton(
      BuildContext context, WidgetRef ref, bool isInWatchlist) {
    return IconButton(
      onPressed: () async {
        final notifier = ref.read(watchlistProvider.notifier);
        final success = await notifier.toggleWatchlist(player.playerId);
        
        if (success && context.mounted) {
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
        color: isInWatchlist ? AppColors.primary : AppColors.textSecondary,
        size: 24,
      ),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
    );
  }

  /// Stat Pill Widget
  Widget _buildStatPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          fontSize: 9,
          color: color,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
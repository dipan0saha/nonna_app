import 'package:flutter/material.dart';

import 'package:nonna_app/core/constants/spacing.dart';
import 'package:nonna_app/core/widgets/empty_state.dart';
import 'package:nonna_app/core/widgets/error_view.dart';
import 'package:nonna_app/core/widgets/shimmer_placeholder.dart';
import 'package:nonna_app/core/extensions/context_extensions.dart';
import 'package:nonna_app/tiles/checklist/providers/checklist_provider.dart';
import 'package:nonna_app/tiles/core/tile_icons.dart';
import 'package:nonna_app/tiles/core/widgets/tile_header.dart';
import 'package:nonna_app/tiles/core/widgets/tile_card.dart';

export 'package:nonna_app/tiles/checklist/providers/checklist_provider.dart'
    show ChecklistItem;

/// Tile widget that displays the onboarding checklist with completion progress.
class ChecklistTile extends StatelessWidget {
  const ChecklistTile({
    super.key,
    required this.items,
    this.completedCount = 0,
    this.progressPercentage = 0.0,
    this.isLoading = false,
    this.error,
    this.onItemToggle,
    this.onRefresh,
  });

  final List<ChecklistItem> items;
  final int completedCount;
  final double progressPercentage;
  final bool isLoading;
  final String? error;

  /// Called when the user taps a checklist item to toggle its completion.
  final void Function(ChecklistItem)? onItemToggle;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return TileCard(
      key: const Key('checklist_tile'),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            AppSpacing.verticalGapS,
            _buildBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final showProgress = !isLoading && error == null && items.isNotEmpty;
    final progressText = Text(
      key: const Key('checklist_progress_text'),
      '$completedCount/${items.isEmpty ? 0 : items.length}',
      style: context.textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );

    return TileHeader(
      icon: TileIcons.checklist,
      title: 'Getting Started',
      actions: [progressText],
      bottom: showProgress
          ? LinearProgressIndicator(
              key: const Key('checklist_progress_bar'),
              value: progressPercentage / 100,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context) {
    if (isLoading) {
      return const Column(
        children: [ShimmerListTile(), ShimmerListTile(), ShimmerListTile()],
      );
    }

    if (error != null) {
      return InlineErrorView(message: error!, onRetry: onRefresh);
    }

    if (items.isEmpty) {
      return const CompactEmptyState(
        message: 'No checklist items',
        icon: Icons.checklist_outlined,
      );
    }

    return Column(
      children: items
          .map((item) => _ChecklistRow(item: item, onToggle: onItemToggle))
          .toList(),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.item, this.onToggle});

  final ChecklistItem item;
  final void Function(ChecklistItem)? onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('checklist_item_${item.id}'),
      onTap: onToggle != null ? () => onToggle!(item) : null,
      borderRadius: BorderRadius.circular(AppSpacing.xs),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              item.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              key: Key('checklist_icon_${item.id}'),
              color: item.isCompleted
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 20,
            ),
            AppSpacing.horizontalGapS,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: context.textTheme.bodyMedium?.copyWith(
                      decoration:
                          item.isCompleted ? TextDecoration.lineThrough : null,
                      color: item.isCompleted
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

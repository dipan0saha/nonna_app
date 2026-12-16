import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:nonna_app/core/constants/spacing.dart';
import 'package:nonna_app/core/themes/colors.dart';
import 'package:nonna_app/core/themes/nonna_theme_extension.dart';
import 'package:nonna_app/core/widgets/empty_state.dart';
import 'package:nonna_app/core/widgets/error_view.dart';
import 'package:nonna_app/core/widgets/shimmer_placeholder.dart';
import 'package:nonna_app/core/extensions/context_extensions.dart';
import 'package:nonna_app/tiles/rsvp_tasks/providers/rsvp_tasks_provider.dart';
import 'package:nonna_app/tiles/core/tile_icons.dart';
import 'package:nonna_app/tiles/core/widgets/tile_header.dart';
import 'package:nonna_app/tiles/core/widgets/tile_card.dart';

/// Tile widget that displays events requiring an RSVP response.
class RsvpTasksTile extends StatelessWidget {
  const RsvpTasksTile({
    super.key,
    required this.events,
    this.isLoading = false,
    this.error,
    this.onEventTap,
    this.onRefresh,
    this.onViewAll,
  });

  /// Events to display with their RSVP state.
  final List<EventWithRSVP> events;
  final bool isLoading;
  final String? error;
  final void Function(EventWithRSVP)? onEventTap;
  final VoidCallback? onRefresh;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return TileCard(
      key: const Key('rsvp_tasks_tile'),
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
    final pendingCount = events.where((e) => e.needsResponse).length;
    final actions = <Widget>[];
    if (onViewAll != null) {
      actions.add(
        TextButton(
          key: const Key('rsvp_tasks_view_all'),
          onPressed: onViewAll,
          child: const Text('View all'),
        ),
      );
    }

    final pendingBadge = pendingCount > 0 && !isLoading
        ? Container(
            key: const Key('pending_rsvp_badge'),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(AppSpacing.l),
            ),
            child: Text(
              '$pendingCount',
              style: context.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        : null;

    return TileHeader(
      icon: TileIcons.rsvpTasks,
      title: 'RSVP Tasks',
      titleSuffix: pendingBadge,
      actions: actions,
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

    if (events.isEmpty) {
      return const CompactEmptyState(
        message: 'No RSVP tasks',
        icon: Icons.check_circle_outline,
      );
    }

    final displayEvents = events.take(3).toList();
    return Column(
      children: displayEvents
          .map((item) => _RsvpTaskRow(item: item, onTap: onEventTap))
          .toList(),
    );
  }
}

class _RsvpTaskRow extends StatelessWidget {
  const _RsvpTaskRow({required this.item, this.onTap});

  final EventWithRSVP item;
  final void Function(EventWithRSVP)? onTap;

  @override
  Widget build(BuildContext context) {
    final event = item.event;
    final dateStr = DateFormat('MMM d, yyyy').format(event.startsAt);

    return InkWell(
      key: Key('rsvp_task_${event.id}'),
      onTap: onTap != null ? () => onTap!(item) : null,
      borderRadius: BorderRadius.circular(AppSpacing.xs),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Icon(
              item.needsResponse ? Icons.pending_actions : Icons.check_circle,
              color: item.needsResponse
                  ? Theme.of(context).colorScheme.primary
                  : context.nonnaTheme.success,
              size: 20,
            ),
            AppSpacing.horizontalGapS,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: context.textTheme.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AppSpacing.verticalGapXS,
                  Text(
                    dateStr,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              key: Key('rsvp_status_${event.id}'),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: item.needsResponse
                    ? AppColors.warningLight
                    : AppColors.successLight,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
              child: Text(
                item.needsResponse ? 'Pending' : 'Responded',
                style: context.textTheme.labelSmall?.copyWith(
                  color: item.needsResponse
                      ? AppColors.warningDark
                      : AppColors.successDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

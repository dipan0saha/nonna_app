import 'package:flutter/material.dart';
import 'package:nonna_app/core/themes/nonna_theme_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import 'package:nonna_app/core/constants/spacing.dart';
import 'package:nonna_app/core/constants/supabase_tables.dart';
import 'package:nonna_app/core/di/providers.dart';
import 'package:nonna_app/core/models/registry_item.dart';
import 'package:nonna_app/features/registry/presentation/providers/registry_screen_provider.dart';
import 'package:nonna_app/features/home/presentation/providers/home_screen_provider.dart';
import 'package:nonna_app/core/enums/user_role.dart';
import 'package:nonna_app/core/router/app_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Registry item detail screen showing full info, purchase status, and actions.
///
/// **Functional Requirements**: Section 3.6.2 - Main App Screens Part II
class RegistryItemDetailScreen extends ConsumerStatefulWidget {
  const RegistryItemDetailScreen({super.key, this.item, this.itemId})
      : assert(
          item != null || itemId != null,
          'Either item or itemId must be supplied',
        );

  /// The registry item to display (optional; fetched by itemId if null)
  final RegistryItem? item;
  final String? itemId;

  @override
  ConsumerState<RegistryItemDetailScreen> createState() =>
      _RegistryItemDetailScreenState();
}

class _RegistryItemDetailScreenState
    extends ConsumerState<RegistryItemDetailScreen> {
  RegistryItem? _resolvedItem;
  bool _isLoadingItem = false;
  String? _resolveError;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _resolvedItem = widget.item;
    } else {
      _isLoadingItem = true;
      _fetchItem();
    }
  }

  Future<void> _fetchItem() async {
    try {
      final databaseService = ref.read(databaseServiceProvider);
      final response = await databaseService
          .select(SupabaseTables.registryItems)
          .eq(SupabaseTables.id, widget.itemId!)
          .single();
      if (!mounted) return;
      setState(() {
        _resolvedItem = RegistryItem.fromJson(response);
        _isLoadingItem = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resolveError = e.toString();
        _isLoadingItem = false;
      });
    }
  }

  bool _isRasterAvatarUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    final lower = url.toLowerCase();
    return !(lower.endsWith('.svg') ||
        lower.contains('.svg?') ||
        lower.endsWith('/svg') ||
        lower.contains('/svg?'));
  }

  Future<void> _launchUrl(String? urlString) async {
    if (urlString == null || urlString.isEmpty) return;
    final url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      debugPrint('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingItem) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_resolveError != null) {
      return Scaffold(
        body: Center(
          child: Text('Failed to load registry item: $_resolveError'),
        ),
      );
    }
    final item = _resolvedItem!;
    final state = ref.watch(registryScreenProvider);
    final itemWithStatus =
        state.items.cast<RegistryItemWithStatus?>().firstWhere(
              (element) => element?.item.id == item.id,
              orElse: () => null,
            );

    final isPurchased = itemWithStatus?.isPurchased ?? false;
    final purchaseCount = itemWithStatus?.purchaseCount ?? 0;
    final isPurchasedByCurrentUser =
        itemWithStatus?.isPurchasedByCurrentUser ?? false;

    final role =
        ref.watch(homeScreenProvider).selectedRole ?? UserRole.follower;
    final isOwner = role == UserRole.owner;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          if (isOwner && !isPurchased)
            IconButton(
              key: const Key('edit_item_button'),
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final updated = await context.push<bool>(
                  AppRoutes.registryItemEditRoute(_resolvedItem!.id),
                  extra: _resolvedItem,
                );

                if (updated == true) {
                  await ref
                      .read(registryScreenProvider.notifier)
                      .refresh(role: role);
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Priority stars
            Row(
              key: const Key('priority_stars'),
              children: [
                Text(
                  'Priority:',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
                AppSpacing.horizontalGapXS,
                ...List.generate(
                  5,
                  (i) => Icon(
                    i < item.priority ? Icons.star : Icons.star_border,
                    color: Theme.of(context).colorScheme.secondary,
                    size: 20,
                  ),
                ),
              ],
            ),
            AppSpacing.verticalGapM,
            // Description
            if (item.description != null) ...[
              Text(
                'Description:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              AppSpacing.verticalGapXS,
              Text(item.description!),
              AppSpacing.verticalGapM,
            ],
            // Link
            if (item.linkUrl != null) ...[
              Text('Item Link:', style: Theme.of(context).textTheme.labelLarge),
              AppSpacing.verticalGapXS,
              InkWell(
                onTap: () => _launchUrl(item.linkUrl),
                child: Text(
                  item.linkUrl!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              AppSpacing.verticalGapM,
            ],
            // Purchase status
            Row(
              key: const Key('purchase_status_row'),
              children: [
                if (isPurchased) ...[
                  Icon(Icons.check_circle, color: context.nonnaTheme.success),
                  AppSpacing.horizontalGapXS,
                  Text(
                    'Purchased',
                    style: TextStyle(
                      color: context.nonnaTheme.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] else ...[
                  const Icon(Icons.radio_button_unchecked),
                  AppSpacing.horizontalGapXS,
                  const Text('Not yet purchased'),
                ],
              ],
            ),
            AppSpacing.verticalGapM,

            // Show purchasers list if it's purchased
            if (isPurchased &&
                itemWithStatus != null &&
                itemWithStatus.purchasers.isNotEmpty) ...[
              Text(
                'Purchased by:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              AppSpacing.verticalGapS,
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: itemWithStatus.purchasers.map((user) {
                  final hasRasterAvatar = _isRasterAvatarUrl(user.avatarUrl);
                  return Chip(
                    avatar: CircleAvatar(
                      backgroundImage: hasRasterAvatar
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                      child: !hasRasterAvatar
                          ? Text(
                              user.displayName.isNotEmpty
                                  ? user.displayName[0].toUpperCase()
                                  : '?',
                            )
                          : null,
                    ),
                    label: Text(user.displayName),
                  );
                }).toList(),
              ),
              AppSpacing.verticalGapM,
            ],

            if (!isPurchased)
              ElevatedButton(
                key: const Key('purchase_button'),
                onPressed: () {
                  if (itemWithStatus != null) {
                    ref
                        .read(registryScreenProvider.notifier)
                        .togglePurchase(itemWithStatus);
                  }
                },
                child: const Text('Mark as Purchased'),
              ),

            if (isPurchased && (isOwner || isPurchasedByCurrentUser))
              OutlinedButton(
                onPressed: () {
                  if (itemWithStatus != null) {
                    ref
                        .read(registryScreenProvider.notifier)
                        .togglePurchase(itemWithStatus);
                  }
                },
                child: const Text('Unmark as Purchased'),
              ),

            if (isPurchased && !isPurchasedByCurrentUser && !isOwner)
              Text(
                'This item has already been purchased.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),

            // Purchase count
            if (purchaseCount > 0) ...[
              AppSpacing.verticalGapS,
              Text(
                'Purchased by $purchaseCount ${purchaseCount == 1 ? 'person' : 'people'}',
              ),
            ],
            AppSpacing.verticalGapM,
            // Created date
            Text(
              'Added: ${DateFormat('MMM d, yyyy').format(item.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

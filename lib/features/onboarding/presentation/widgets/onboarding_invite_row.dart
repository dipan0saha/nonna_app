import 'package:flutter/material.dart';

import 'package:nonna_app/core/themes/nonna_theme_extension.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nonna_app/features/onboarding/presentation/models/invite_relationship_option.dart';

class OnboardingInviteRow extends StatelessWidget {
  const OnboardingInviteRow({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.relationship,
    required this.onRelationshipChanged,
    this.showOwnerBadge = false,
    this.onRemove,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final InviteRelationshipOption relationship;
  final ValueChanged<InviteRelationshipOption> onRelationshipChanged;
  final bool showOwnerBadge;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: showOwnerBadge
              ? context.nonnaTheme.sageDark
              : Theme.of(context).colorScheme.outline,
        ),
        color: showOwnerBadge
            ? context.nonnaTheme.sageTint.withValues(alpha: 0.35)
            : Theme.of(context).colorScheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Invitee',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              if (showOwnerBadge)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: context.nonnaTheme.sageTint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Co-owner',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.nonnaTheme.sageDark,
                    ),
                  ),
                ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.close, size: 18),
                  color: context.nonnaTheme.muted,
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: 'Name'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'Email'),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: relationship.pickerLabel,
            decoration: const InputDecoration(hintText: 'Relationship'),
            items: kInviteRelationshipOptions
                .map(
                  (r) => DropdownMenuItem(
                    value: r.pickerLabel,
                    child: Text(r.pickerLabel),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              final option = InviteRelationshipOption.tryParsePickerLabel(
                value,
              );
              if (option != null) onRelationshipChanged(option);
            },
          ),
          const SizedBox(height: 8),
          TextField(
            readOnly: true,
            enabled: false,
            decoration: InputDecoration(
              hintText: 'Phone (coming soon)',
              hintStyle: GoogleFonts.inter(color: context.nonnaTheme.muted),
            ),
          ),
        ],
      ),
    );
  }
}

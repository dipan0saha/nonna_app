/// Normalizes relationship labels before persisting on invitations/memberships.
///
/// [relationship_label] must be baby-relative (Mother, Father, …). Inviter
/// picker may still pass spouse aliases (Wife, Husband).
String normalizeMembershipRelationshipLabel(String label) {
  final trimmed = label.trim();
  switch (trimmed) {
    case 'Wife':
      return 'Mother';
    case 'Husband':
      return 'Father';
    default:
      return trimmed;
  }
}

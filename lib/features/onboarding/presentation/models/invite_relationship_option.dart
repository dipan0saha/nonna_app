/// Inviter-facing relationship choice vs baby-facing membership label (#381).
class InviteRelationshipOption {
  const InviteRelationshipOption({
    required this.pickerLabel,
    required this.membershipLabel,
    required this.grantsCoOwner,
  });

  /// Shown in the batch-invite relationship dropdown (inviter-relative).
  final String pickerLabel;

  /// Stored on invitations and `baby_memberships` (baby-relative).
  final String membershipLabel;

  /// Wife/Husband selections grant co-owner role.
  final bool grantsCoOwner;

  static InviteRelationshipOption? tryParsePickerLabel(String label) {
    for (final option in kInviteRelationshipOptions) {
      if (option.pickerLabel == label) return option;
    }
    return null;
  }
}

const List<InviteRelationshipOption> kInviteRelationshipOptions = [
  InviteRelationshipOption(
    pickerLabel: 'Wife',
    membershipLabel: 'Mother',
    grantsCoOwner: true,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Husband',
    membershipLabel: 'Father',
    grantsCoOwner: true,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Grandma',
    membershipLabel: 'Grandma',
    grantsCoOwner: false,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Grandpa',
    membershipLabel: 'Grandpa',
    grantsCoOwner: false,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Aunt',
    membershipLabel: 'Aunt',
    grantsCoOwner: false,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Uncle',
    membershipLabel: 'Uncle',
    grantsCoOwner: false,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Godmother',
    membershipLabel: 'Godmother',
    grantsCoOwner: false,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Godfather',
    membershipLabel: 'Godfather',
    grantsCoOwner: false,
  ),
  InviteRelationshipOption(
    pickerLabel: 'Family Friend',
    membershipLabel: 'Family Friend',
    grantsCoOwner: false,
  ),
];

import 'package:flutter_test/flutter_test.dart';
import 'package:nonna_app/features/onboarding/presentation/models/invite_relationship_option.dart';

void main() {
  group('InviteRelationshipOption', () {
    test('Wife maps to Mother and grants co-owner', () {
      final wife = kInviteRelationshipOptions.first;
      expect(wife.pickerLabel, 'Wife');
      expect(wife.membershipLabel, 'Mother');
      expect(wife.grantsCoOwner, isTrue);
    });

    test('Husband maps to Father and grants co-owner', () {
      final husband = kInviteRelationshipOptions[1];
      expect(husband.pickerLabel, 'Husband');
      expect(husband.membershipLabel, 'Father');
      expect(husband.grantsCoOwner, isTrue);
    });

    test('Grandma uses same membership label and is follower', () {
      final grandma = InviteRelationshipOption.tryParsePickerLabel('Grandma');
      expect(grandma, isNotNull);
      expect(grandma!.membershipLabel, 'Grandma');
      expect(grandma.grantsCoOwner, isFalse);
    });

    test('tryParsePickerLabel returns null for unknown label', () {
      expect(InviteRelationshipOption.tryParsePickerLabel('Cousin'), isNull);
    });
  });
}

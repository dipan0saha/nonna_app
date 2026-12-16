import 'package:flutter_test/flutter_test.dart';
import 'package:nonna_app/features/baby_profile/utils/membership_relationship_label.dart';

void main() {
  group('normalizeMembershipRelationshipLabel', () {
    test('maps Wife to Mother', () {
      expect(normalizeMembershipRelationshipLabel('Wife'), 'Mother');
    });

    test('maps Husband to Father', () {
      expect(normalizeMembershipRelationshipLabel('Husband'), 'Father');
    });

    test('trims and leaves other labels unchanged', () {
      expect(normalizeMembershipRelationshipLabel('  Grandma  '), 'Grandma');
      expect(normalizeMembershipRelationshipLabel('Aunt'), 'Aunt');
    });
  });
}

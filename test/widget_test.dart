// Minimal smoke test for the data layer. The full app widget tree requires
// Firebase initialization, so this verifies a pure model round-trip instead.

import 'package:flutter_test/flutter_test.dart';
import 'package:social_app/features/users/data/models/user_model.dart';

void main() {
  test('UserModel round-trips through toMap / fromJson', () {
    final user = UserModel(
      uId: '1',
      name: 'Sam',
      email: 'sam@example.com',
      phone: '000',
      bio: 'hello',
      isEmailVerified: true,
    );

    final restored = UserModel.fromJson(user.toMap());

    expect(restored.uId, '1');
    expect(restored.name, 'Sam');
    expect(restored.email, 'sam@example.com');
    expect(restored.isEmailVerified, true);
  });
}

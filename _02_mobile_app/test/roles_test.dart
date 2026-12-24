import 'package:DigitalTwin/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an unknown or missing role counts as viewer', () {
    expect(roleFromStoredName('owner'), AppRole.viewer);
    expect(roleFromStoredName(null), AppRole.viewer);
  });

  test('only an admin can manage machines and users', () {
    for (final role in AppRole.values) {
      final perms = Permissions(role);
      expect(perms.canAddMachines, role == AppRole.admin);
      expect(perms.canDeleteMachines, role == AppRole.admin);
      expect(perms.canManageUsers, role == AppRole.admin);
      expect(perms.canChangeSettings, role == AppRole.admin);
    }
  });

  test('an engineer can edit only their own reports', () {
    const engineer = Permissions(AppRole.engineer);
    expect(engineer.canWriteReports, isTrue);
    expect(engineer.canEditOwnReport('me', 'me'), isTrue);
    expect(engineer.canEditOwnReport('other', 'me'), isFalse);
    expect(engineer.canEditAnyReport, isFalse);
  });

  test('a viewer or a deactivated admin cannot write', () {
    for (final perms in const [
      Permissions(AppRole.viewer),
      Permissions(AppRole.admin, isActive: false),
    ]) {
      expect(perms.canWriteReports, isFalse);
      expect(perms.canActOnMachine, isFalse);
      expect(perms.canManageUsers, isFalse);
      expect(perms.canEditOwnReport('me', 'me'), isFalse);
    }
  });
}

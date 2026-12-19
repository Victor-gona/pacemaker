enum UserRole { volunteer, coordinator, superCoordinator }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.volunteer => 'Volunteer',
    UserRole.coordinator => 'Coordinator',
    UserRole.superCoordinator => 'Super coordinator',
  };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.mustChangePassword = false,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;

  /// True while the user is still on the temporary password a coordinator
  /// gave them. They must choose their own before using the app.
  final bool mustChangePassword;

  AppUser copyWith({bool? mustChangePassword}) => AppUser(
    id: id,
    name: name,
    email: email,
    role: role,
    mustChangePassword: mustChangePassword ?? this.mustChangePassword,
  );
}
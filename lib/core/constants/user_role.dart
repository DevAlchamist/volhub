enum UserRole {
  organizer,
  volunteer,
  attendee;

  String get id => name;

  static UserRole? fromId(String? id) {
    if (id == null) return null;
    for (final role in UserRole.values) {
      if (role.id == id) return role;
    }
    return null;
  }
}

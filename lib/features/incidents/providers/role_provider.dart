import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Role {
  backend('Backend Engineer'),
  sre('Site Reliability Engineer (SRE)'),
  security('Security Engineer');

  final String displayName;
  const Role(this.displayName);
}

final currentRoleProvider = StateProvider<Role?>((ref) => null);

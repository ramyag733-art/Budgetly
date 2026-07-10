// lib/feature/authentication/data/local/local_user_persistence.dart

import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as domain;

/// Simple in‑memory persistence for cached user data.
/// This replaces the previous Drift implementation to avoid code‑generation
/// during tests and keep the data layer lightweight.
class LocalUserPersistence {
  final Map<String, domain.User> _cache = {};

  /// Insert or update a user in the cache.
  Future<void> upsertUser(domain.User user) async {
    _cache[user.uid] = user;
  }

  /// Retrieve a cached user by uid. Returns null if not present.
  Future<domain.User?> getUser(String uid) async {
    return _cache[uid];
  }

  /// Clear the entire cache.
  Future<void> clearAll() async {
    _cache.clear();
  }
}

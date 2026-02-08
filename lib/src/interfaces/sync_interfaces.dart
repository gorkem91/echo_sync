/// Defines the contract for data models.
abstract class SyncableModel {
  String get id;
  Map<String, dynamic> toJson();
}

/// Interface for Local Storage (SQLite, Hive, etc.)
abstract class LocalDataSource<T extends SyncableModel> {
  Future<void> save(T data, {bool syncNeeded = true});
  Future<List<T>> getPendingItems();
  Future<void> markAsSynced(String id);
  Future<void> delete(String id);
}

/// Interface for Remote API (REST, GraphQL, etc.)
abstract class RemoteDataSource<T extends SyncableModel> {
  Future<T> create(T data); // Copilot 'upload' dedi ama biz 'create' kullanacağız standardı bozma.
  Future<T> update(T data);
  Future<void> delete(String id);
}
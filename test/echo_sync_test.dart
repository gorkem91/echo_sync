import 'package:flutter_test/flutter_test.dart';
import 'package:echo_sync/echo_sync.dart';

// Test Model
class TestModel implements SyncableModel {
  @override
  final String id;
  final String name;
  TestModel(this.id, this.name);
  @override
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

// Mock Local DB
class MockLocalDataSource implements LocalDataSource<TestModel> {
  final List<TestModel> storage = [];

  @override
  Future<void> save(TestModel data, {bool syncNeeded = true}) async {
    storage.add(data);
  }

  @override
  Future<List<TestModel>> getPendingItems() async => storage;

  @override
  Future<void> markAsSynced(String id) async {} // Test için boş bıraktık

  @override
  Future<void> delete(String id) async {}
}

// Mock Remote API
class MockRemoteDataSource implements RemoteDataSource<TestModel> {
  @override
  Future<TestModel> create(TestModel data) async => data;

  @override
  Future<TestModel> update(TestModel data) async => data;

  @override
  Future<void> delete(String id) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Writes to local DB correctly', () async {
    final localDB = MockLocalDataSource();
    final remoteAPI = MockRemoteDataSource();
    final manager = SyncManager<TestModel>(
      localDataSource: localDB,
      remoteDataSource: remoteAPI,
    );

    final data = TestModel('1', 'Test');
    await manager.write(data);

    expect(localDB.storage.length, 1);
    expect(localDB.storage.first.id, '1');
  });
}
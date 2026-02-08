import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'interfaces/sync_interfaces.dart';

class SyncManager<T extends SyncableModel> {
  final LocalDataSource<T> _localDataSource;
  final RemoteDataSource<T> _remoteDataSource;
  final Connectivity _connectivity = Connectivity();

  SyncManager({
    required LocalDataSource<T> localDataSource,
    required RemoteDataSource<T> remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource {
    _initConnectivityListener();
  }

  void _initConnectivityListener() {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (results.contains(ConnectivityResult.mobile) || 
          results.contains(ConnectivityResult.wifi)) {
        processQueue();
      }
    });
  }

  Future<void> write(T data) async {
    // 1. Önce Locale Yaz
    await _localDataSource.save(data, syncNeeded: true);

    // 2. İnternet varsa hemen göndermeyi dene
    if (await _hasConnection()) {
      try {
        await _remoteDataSource.create(data);
        await _localDataSource.markAsSynced(data.id);
      } catch (e) {
        // Hata olursa sessiz kal, kuyrukta (pending) kalmaya devam etsin.
        // Immediate sync failed. Item queued. (use logging framework in production)
      }
    }
  }

  Future<void> processQueue() async {
    if (!await _hasConnection()) return;

    final pendingItems = await _localDataSource.getPendingItems();

    for (final item in pendingItems) {
      try {
        await _remoteDataSource.create(item);
        await _localDataSource.markAsSynced(item.id);
      } catch (e) {
        // Queue sync failed for [32m${item.id}[0m: $e (use logging framework in production)
      }
    }
  }

  Future<bool> _hasConnection() async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }
}
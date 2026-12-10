import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kora_remote/app/database_key_store.dart';
import 'package:kora_remote/src/rust/api/engine.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'engine_providers.g.dart';

const _databaseFileName = 'kora_remote.db';

@Riverpod(keepAlive: true)
DatabaseKeyStore databaseKeyStore(Ref ref) =>
    const SecureDatabaseKeyStore(FlutterSecureStorage());

@Riverpod(keepAlive: true)
Future<RemoteEngine> remoteEngine(Ref ref) async {
  final directory = await getApplicationSupportDirectory();
  final key = await ref.watch(databaseKeyStoreProvider).loadOrCreate();
  return await RemoteEngine.open(
    databasePath: '${directory.path}/$_databaseFileName',
    key: key,
  );
}

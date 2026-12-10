import 'package:kora_remote/app/engine_providers.dart';
import 'package:kora_remote/features/data/data/bridge_user_data_repository.dart';
import 'package:kora_remote/features/data/data/picker_data_file_store.dart';
import 'package:kora_remote/features/data/domain/user_data.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_providers.g.dart';

@Riverpod(keepAlive: true)
UserDataRepository userDataRepository(Ref ref) =>
    BridgeUserDataRepository(() => ref.read(remoteEngineProvider.future));

@Riverpod(keepAlive: true)
DataFileStore dataFileStore(Ref ref) => const PickerDataFileStore();

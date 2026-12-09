import 'package:brick_remote/features/devices/domain/local_network.dart';

class MemoryLocalNetwork implements LocalNetwork {
  new({this.current = NetworkAccess.notRequired, this.answer});

  NetworkAccess current;
  NetworkAccess? answer;
  final List<String> events = [];

  @override
  Future<NetworkAccess> access() async => current;

  @override
  Future<NetworkAccess> request() async {
    events.add('request');
    return current = answer ?? current;
  }

  @override
  Future<void> openSettings() async => events.add('settings');

  @override
  Future<void> beginSearch() async => events.add('begin');

  @override
  Future<void> endSearch() async => events.add('end');
}

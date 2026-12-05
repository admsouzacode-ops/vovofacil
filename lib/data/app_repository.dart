import 'package:vovofacil/models/app_state.dart';

abstract class AppRepository {
  Future<AppStateData> load();

  Future<void> save(AppStateData state);
}

class MemoryRepository implements AppRepository {
  MemoryRepository(this.state);

  AppStateData state;
  int saves = 0;

  @override
  Future<AppStateData> load() async => state;

  @override
  Future<void> save(AppStateData value) async {
    state = value;
    saves += 1;
  }
}

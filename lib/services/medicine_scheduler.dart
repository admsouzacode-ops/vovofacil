import 'package:vovofacil/models/app_state.dart';

abstract class MedicineScheduler {
  Future<void> init();

  Future<bool> requestPermission();

  Future<void> sync(List<Medicine> medicines);
}

class NoopScheduler implements MedicineScheduler {
  bool permissionGranted = true;
  List<Medicine>? lastSynced;
  int syncs = 0;

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> sync(List<Medicine> medicines) async {
    lastSynced = medicines;
    syncs += 1;
  }
}

import 'package:admin/utils/utils.dart';
import 'package:get/get.dart';

class HospitalRidesController extends GetxController {
  final incoming = Rx<List<dynamic>>([]);
  final history = Rx<List<dynamic>>([]);
  final isLoadingIncoming = false.obs;
  final isLoadingHistory = false.obs;

  Future<void> loadIncoming() async {
    isLoadingIncoming.value = true;
    try {
      final res = await httpPostRequest(route: "/api/v2/hospital/rides/incoming/list", body: {"limit": 20, "skip": 0});
      incoming.value = List.from(res ?? []);
    } catch (e) {
      safePrint(e);
    } finally {
      isLoadingIncoming.value = false;
    }
  }

  Future<void> loadHistory() async {
    isLoadingHistory.value = true;
    try {
      final res = await httpPostRequest(route: "/api/v2/hospital/rides/history", body: {"limit": 20, "skip": 0});
      history.value = List.from(res ?? []);
    } catch (e) {
      safePrint(e);
    } finally {
      isLoadingHistory.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadIncoming();
    loadHistory();
  }
}

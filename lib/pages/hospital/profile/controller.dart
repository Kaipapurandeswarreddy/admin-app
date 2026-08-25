import 'package:admin/models/hospital.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class HospitalProfileController extends GetxController {
  final hospital = Rx<Hospital?>(null);
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    isLoading.value = true;
    try {
      final res = await httpPostRequest(route: "/api/v2/hospital/profile", body: {});
      hospital.value = Hospital.fromJSON(Map<String, dynamic>.from(res));
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to load hospital profile");
    } finally {
      isLoading.value = false;
    }
  }
}

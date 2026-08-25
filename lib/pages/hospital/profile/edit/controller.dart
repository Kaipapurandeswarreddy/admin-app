import 'package:admin/models/hospital.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalProfileEditController extends GetxController {
  final Hospital hospital;
  HospitalProfileEditController(this.hospital);

  String openingTime = "";
  String closingTime = "";
  final alwaysOpen = false.obs;
  List<String> selectedServices = [];

  @override
  void onInit() {
    super.onInit();
    openingTime = hospital.timing.start;
    closingTime = hospital.timing.end;
    alwaysOpen.value = hospital.alwaysOpen;
    selectedServices = List<String>.from(hospital.services);
  }

  Future<void> handleSave() async {
    if (!alwaysOpen.value && (openingTime.isEmpty || closingTime.isEmpty)) {
      Fluttertoast.showToast(msg: "Select opening and closing time");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/profile/update",
        body: {
          "timing": {"start": openingTime, "end": closingTime},
          "always_open": alwaysOpen.value,
          "services": selectedServices,
        },
      );
      Fluttertoast.showToast(msg: "Hospital updated");
      Get.back(result: "updated");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Update failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}

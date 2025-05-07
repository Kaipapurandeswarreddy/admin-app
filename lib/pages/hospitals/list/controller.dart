import 'package:admin/models/hospital.dart';
import 'package:admin/pages/hospitals/edit/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalListController extends GetxController {
  final hospitals = Rx<List<Hospital>>([]);

  @override
  void onInit() {
    super.onInit();
    loadHospitals();
  }

  Future<void> loadHospitals() async {
    Get.context!.loaderOverlay.show();
    await Hospital.fetchAndStore();
    hospitals.value = await Hospital.loadFromLocal();
    Get.context!.loaderOverlay.hide();
  }

  Future<void> handleDelete(Hospital hospital) async {
    final confirmation = await requestConfirmation(title: "Confirm deletion", content: "You are about to delete the hospital: ${hospital.name} \n ID: ${hospital.id}");
    if (!confirmation) return;

    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/admin/hospital/delete",
        body: {
          "hospital_id": hospital.id,
        },
      );
      await Hospital.fetchAndStore();
      await loadHospitals();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleEdit(Hospital hospital) async {
    final response = await Get.to(() => HospitalEditScreen(hospital: hospital));
    if (response == "updated") {
      await loadHospitals();
    }
  }
}

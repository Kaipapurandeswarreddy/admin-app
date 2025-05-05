import 'package:admin/models/ambulance_types.dart';
import 'package:admin/pages/ambulance/edit/page.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class AmbulanceListController extends GetxController {
  final ambulanceList = Rx<List<AmbulanceType>>([]);

  @override
  void onInit() {
    super.onInit();
    loadAmbulances();
  }

  Future<void> loadAmbulances() async {
    Get.context!.loaderOverlay.show();
    await AmbulanceType.fetchAndStore();
    ambulanceList.value = await AmbulanceType.loadFromLocal();
    Get.context!.loaderOverlay.hide();
  }

  // Future<void> handleDelete(AmbulanceType ambulance) async {
  //   final confirmation = await requestConfirmation(title: "Confirm deletion", content: "You are about to delete the ambulance type: ${ambulance.name} \n ID: ${ambulance.id}");
  //   if (!confirmation) return;
  //
  //   try {
  //     Get.context!.loaderOverlay.show();
  //     final response = await httpPostRequest(
  //       route: "/admin/ambulance/types/delete",
  //       body: {
  //         "type_id": ambulance.id,
  //       },
  //     );
  //     await AmbulanceType.fetchAndStore();
  //     await loadAmbulances();
  //   } on HTTPException catch (e) {
  //     Fluttertoast.showToast(msg: e.detail);
  //   } catch (e) {
  //     safePrint(e);
  //     Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
  //   } finally {
  //     Get.context!.loaderOverlay.hide();
  //   }
  // }

  Future<void> handleUpdate(AmbulanceType ambulance) async {
    await Get.to(() => AmbulanceEditScreen(ambulanceType: ambulance));
    await loadAmbulances();
  }
}

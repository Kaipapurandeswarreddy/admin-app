import 'package:admin/models/ride.dart';
import 'package:admin/models/user.dart';
import 'package:admin/pages/rides/list/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class UserListController extends GetxController {
  final list = Rx<List<User>>([]);

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/v2/admin/users/list", body: {});
      final temp = List.from(response).map((j) => User.fromJSON(j)).toList();
      list.value = temp;
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> showRideHistory(User user) async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/v2/admin/rides/user/list", body: {"id": user.id});
      final rides = List.from(response).map((j) => Ride.fromJSON(j)).toList();
      Get.to(() => RidesListScreen(title: "User: ${user.name}", rides: rides));
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context?.loaderOverlay.hide();
    }
  }
}

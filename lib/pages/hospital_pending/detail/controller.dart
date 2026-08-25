import 'package:admin/models/pending_hospital.dart';
import 'package:admin/utils/utils.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class PendingHospitalDetailController extends GetxController {
  final PendingHospital pending;
  PendingHospitalDetailController(this.pending);

  Future<void> handleApprove() async {
    final confirm = await requestConfirmation(title: "Approve hospital?", content: "Approve ${pending.name}? This will create the hospital and activate MD account.");
    if (!confirm) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/admin/hospitals/pending/approve", body: {"id": pending.id});
      Fluttertoast.showToast(msg: "Hospital approved");
      Get.back(result: "updated");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Approve failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleReject() async {
    final reason = await getRejectReason();
    if (reason == null || reason.trim().isEmpty) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/admin/hospitals/pending/reject", body: {"id": pending.id, "error_message": reason});
      Fluttertoast.showToast(msg: "Hospital rejected");
      Get.back(result: "updated");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Reject failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<String?> getRejectReason() async {
    final ctrl = TextEditingController();
    return await showDialog<String>(
      context: Get.context!,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Reject reason".tr),
        content: CustomInputField(controller: ctrl, title: "Reason".tr, placeholder: "-Enter-".tr, leading: Icons.edit, textInputType: TextInputType.text, maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel".tr)),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text("Reject".tr),
          ),
        ],
      ),
    );
  }
}

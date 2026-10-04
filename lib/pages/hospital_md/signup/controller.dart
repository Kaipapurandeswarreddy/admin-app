import 'dart:async';

import 'package:admin/pages/hospital_md/pending/controller.dart';
import 'package:admin/pages/hospital_md/pending/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';

final nameRegEx = RegExp(r"\b([a-zA-Z. ']+ *)+");
final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
final mobileRegex = RegExp(r"^[6-9][0-9]{9}$");
final otpRegex = RegExp(r"^[0-9]{6}$");

class HospitalMDSignupController extends GetxController {
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final emailController = TextEditingController();
  final mdNumberController = TextEditingController();
  final officialNumberController = TextEditingController();
  final cityController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final otpController = TextEditingController();

  final isOTPSent = false.obs;
  final isFetchingLocation = false.obs;
  final resendSeconds = 0.obs;
  Timer? _resendTimer;

  Future<void> handleRequestOTP() async {
    if (resendSeconds.value > 0) {
      Fluttertoast.showToast(msg: "Please wait ${resendSeconds.value}s to resend");
      return;
    }
    if (!mobileRegex.hasMatch(mdNumberController.text)) {
      Fluttertoast.showToast(msg: "Enter valid MD mobile number");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/md/request-otp",
        body: {"mobile": mdNumberController.text},
      );
      isOTPSent.value = true;
      resendSeconds.value = 60;
      _resendTimer?.cancel();
      _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (resendSeconds.value <= 1) {
          t.cancel();
          resendSeconds.value = 0;
        } else {
          resendSeconds.value--;
        }
      });
      Fluttertoast.showToast(msg: "OTP sent to MD number");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to send OTP");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleSignup() async {
    if (await _checkInvalidInputs()) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/md/signup",
        body: {
          "name": nameController.text.trim(),
          "address": addressController.text.trim(),
          "email": emailController.text.trim(),
          "md_number": mdNumberController.text.trim(),
          "official_number": officialNumberController.text.trim(),
          "city": cityController.text.trim(),
          "lat": double.parse(latitudeController.text),
          "lng": double.parse(longitudeController.text),
          "otp": otpController.text.trim(),
        },
      );
      final submittedMobile = mdNumberController.text.trim();
      Fluttertoast.showToast(msg: "Signup submitted for verification");
      // Persist for cold-start resume: no tokens are issued pre-approval, so
      // without this the pending screen is lost when the app process dies.
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(pendingMDMobileKey, submittedMobile);
      } catch (e) {
        safePrint(e);
      }
      Get.off(() => HospitalMDPendingScreen(mobile: submittedMobile));
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error, try again");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<bool> _checkInvalidInputs() async {
    if (!nameRegEx.hasMatch(nameController.text)) {
      Fluttertoast.showToast(msg: "Invalid name");
      return true;
    }
    if (addressController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Address required");
      return true;
    }
    if (!emailRegex.hasMatch(emailController.text.trim())) {
      Fluttertoast.showToast(msg: "Invalid email");
      return true;
    }
    if (!mobileRegex.hasMatch(mdNumberController.text)) {
      Fluttertoast.showToast(msg: "Invalid MD number");
      return true;
    }
    if (!mobileRegex.hasMatch(officialNumberController.text)) {
      Fluttertoast.showToast(msg: "Invalid official hospital number");
      return true;
    }
    if (mdNumberController.text == officialNumberController.text) {
      Fluttertoast.showToast(msg: "MD and official numbers must differ");
      return true;
    }
    if (cityController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "City required");
      return true;
    }
    final lat = double.tryParse(latitudeController.text);
    if (lat == null || lat < -90 || lat > 90) {
      Fluttertoast.showToast(msg: "Invalid latitude");
      return true;
    }
    final lng = double.tryParse(longitudeController.text);
    if (lng == null || lng < -180 || lng > 180) {
      Fluttertoast.showToast(msg: "Invalid longitude");
      return true;
    }
    if (!otpRegex.hasMatch(otpController.text)) {
      Fluttertoast.showToast(msg: "Enter 6-digit OTP");
      return true;
    }
    return false;
  }

  Future<void> fillCurrentLocation() async {
    isFetchingLocation.value = true;
    try {
      Location location = Location();
      PermissionStatus permissionStatus = await location.requestPermission();
      if (!(permissionStatus == PermissionStatus.granted || permissionStatus == PermissionStatus.grantedLimited)) {
        Fluttertoast.showToast(msg: "Location permission denied");
        return;
      }
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          Fluttertoast.showToast(msg: "Location Service turned off");
          return;
        }
      }
      final data = await location.getLocation();
      if (data.latitude == null || data.longitude == null) throw "Unable to find location";
      latitudeController.text = data.latitude.toString();
      longitudeController.text = data.longitude.toString();
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Couldn't fetch location");
    } finally {
      isFetchingLocation.value = false;
    }
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}

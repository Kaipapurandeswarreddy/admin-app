import 'package:admin/models/hospital.dart';
import 'package:admin/pages/hospitals/edit/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalListController extends GetxController {
  final hospitals = Rx<List<Hospital>>([]);
  final filteredHospitals = Rx<List<Hospital>>([]);
  final searchQuery = "".obs;
  final sortOption = "name_asc".obs;
  final filterOption = "all".obs;
  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadHospitals();
    ever(searchQuery, (_) => _applyFilters());
    ever(sortOption, (_) => _applyFilters());
    ever(filterOption, (_) => _applyFilters());
  }

  Future<void> loadHospitals() async {
    Get.context!.loaderOverlay.show();
    await Hospital.fetchAndStore();
    final list = await Hospital.loadFromLocal();
    hospitals.value = list;
    _applyFilters();
    Get.context!.loaderOverlay.hide();
  }

  void setSearchQuery(String q) {
    searchQuery.value = q;
  }

  void setSortOption(String option) {
    sortOption.value = option;
  }

  void setFilterOption(String option) {
    filterOption.value = option;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void _applyFilters() {
    var list = List<Hospital>.from(hospitals.value);
    // filter by source/mode
    if (filterOption.value == "seeded") {
      list = list.where((h) => h.isSeeded).toList();
    } else if (filterOption.value == "md") {
      list = list.where((h) => !h.isSeeded).toList();
    }
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((h) {
        final name = h.name.tr.toLowerCase();
        final city = h.city.tr.toLowerCase();
        final address = h.address.tr.toLowerCase();
        return name.contains(q) || city.contains(q) || address.contains(q);
      }).toList();
    }
    switch (sortOption.value) {
      case "name_asc":
        list.sort((a, b) => a.name.tr.toLowerCase().compareTo(b.name.tr.toLowerCase()));
        break;
      case "name_desc":
        list.sort((a, b) => b.name.tr.toLowerCase().compareTo(a.name.tr.toLowerCase()));
        break;
      case "city_asc":
        list.sort((a, b) => a.city.tr.toLowerCase().compareTo(b.city.tr.toLowerCase()));
        break;
      case "recent":
        list.sort((a, b) => b.id.compareTo(a.id));
        break;
    }
    filteredHospitals.value = list;
  }

  Future<void> handleDelete(Hospital hospital) async {
    final confirmation = await requestConfirmation(title: "Confirm deletion", content: "You are about to delete the hospital: ${hospital.name} \n ID: ${hospital.id}");
    if (!confirmation) return;

    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/hospitals/delete",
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

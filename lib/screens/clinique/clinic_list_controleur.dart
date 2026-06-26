import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:clinique_n_patient/api/core_apis.dart';
import '../service/model/service_list_modele.dart';
import 'model/clinic_detail_modele.dart';
import 'model/clinics_res_modele.dart';

class ClinicListController extends GetxController {
  Rx<Future<RxList<Clinic>>> clinicsFuture = Future(() => RxList<Clinic>()).obs;
  RxBool chargement = false.obs;
  RxList<Clinic> clinics = RxList();
  RxBool isLastPage = false.obs;
  RxInt page = 1.obs;
  Rx<ServiceElement> service = ServiceElement().obs;
  RxList selectedServicesId = RxList();
  Rx<Clinic> selectedClinic = Clinic(clinicSession: ClinicSession()).obs;

  ///Search
  TextEditingController searchClinicCont = TextEditingController();
  RxBool isSearchClinicText = false.obs;
  StreamController<String> searchClinicStream = StreamController<String>();
  final _scrollController = ScrollController();
  RxBool isSearchText = false.obs;
  RxInt isPopular = (-1).obs;
  RxString serviceType = "".obs;
  RxString priceMin = ''.obs;
  RxString priceMax = ''.obs;
  RxInt clinicId = (-1).obs;

  @override
  void onInit() {
    _scrollController.addListener(() => Get.context != null ? hideKeyboard(Get.context) : null);
    searchClinicStream.stream.debounce(const Duration(seconds: 1)).listen((s) {
      getClinicList();
    });
    if (Get.arguments is ServiceElement) {
      service(Get.arguments);
    }
    else if(Get.arguments   is Map){

      getClinicList();
    }
    else if (Get.arguments is int) {
      clinicId(Get.arguments as int);
      log('clinicId==== $clinicId');
      getClinicList();
    }
    getClinicList();
    super.onInit();
  }

  Future<void> getClinicList({bool showLoader = true}) async {
    if (showLoader) {
      chargement(true);
    }
    await clinicsFuture(
      CoreServiceApis.getClinics(
        page: page.value,
        clinics: clinics,
        serviceId: service.value.id,
        search: searchClinicCont.text.trim(),
        servicePriceMin: priceMin.value,
        servicePriceMax: priceMax.value,
        clinicId: clinicId.value,
        isPopulars: isPopular.value,
        lastPageCallBack: (p0) {
          isLastPage(p0);
        },
      ),
    ).then((value) {
      log('value.length ==> ${value.length}');
    }).catchError((e) {
      chargement(false);
      log("getClinics error $e");
    }).whenComplete(() => chargement(false));
  }

  @override
  void onClose() {
    searchClinicStream.close();
    if (Get.context != null) {
      _scrollController.removeListener(() => hideKeyboard(Get.context));
    }
    super.onClose();
  }
}

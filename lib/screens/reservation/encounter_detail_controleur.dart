// ignore_for_file: depend_on_referenced_packages

import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../api/core_apis.dart';
import 'model/encounter_detail_modele.dart';

class EncounterDetailController extends GetxController {
  RxBool chargement = false.obs;

  Rx<Future<EncounterDetailModel>> getEncounterDetails = Future(() => EncounterDetailModel(data: EncounterData(soap: Soap()))).obs;

  Rx<EncounterData> encounterDetail = EncounterData(soap: Soap()).obs;

  RxInt encounterId = (-1).obs;

  @override
  void onInit() {
    if (Get.arguments is int) {
      encounterId(Get.arguments as int);
    }
    init(showLoader: false);
    super.onInit();
  }

  ///Get Encounter Detail
  Future<void> init({bool showLoader = true}) async {
    if (showLoader) {
      chargement(true);
    }
    await getEncounterDetails(
      CoreServiceApis.getEncounterDetail(encounterId: encounterId.value),
    ).then((value) {
      encounterDetail(value.data);
      chargement(false);
    }).catchError((e) {
      chargement(false);
      log(e.toString());
    }).whenComplete(() => chargement(false));
  }
}

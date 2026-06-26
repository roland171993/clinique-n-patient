// ignore_for_file: depend_on_referenced_packages

import 'package:get/get.dart';
import 'package:clinique_n_patient/utils/constants.dart';
import 'package:clinique_n_patient/utils/local_storage.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../utils/app_common.dart';
import '../../dashboard/dashboard_ecran.dart';
import '../../home/home_controleur.dart';
import '../../../api/auth_apis.dart';

class ProfileController extends GetxController {
  RxBool chargement = false.obs;
  RxBool isWalletLoading = false.obs;
  RxBool isAutoUpdateOn = false.obs;

  @override
  void onInit() {
    init();
    super.onInit();
  }

  void init() {
    getAboutPageData();
    isWalletLoading(true);
    AuthServiceApis.getUserWallet().whenComplete(() => isWalletLoading(false));
    isAutoUpdateOn(getValueFromLocal(AutoUpdateConst.isAutoUpdateOn) ?? false);
  }

  Future<void> handleLogout() async {
    if (chargement.value) return;
    chargement(true);
    log('HANDLELOGOUT: called');
    await AuthServiceApis.logoutApi().then((value) {
      chargement(false);
    }).catchError((e) {
      toast(e.toString());
    }).whenComplete(() {
      AuthServiceApis.clearData();
      isLoggedIn.value = false;
      setValueToLocal(SharedPreferenceConst.IS_LOGGED_IN, false);
      Get.offAll(
        () => DashboardScreen(),
        binding: BindingsBuilder(() {
          Get.put(HomeController());
        }),
      );
    });
  }

  ///Get About Pages
  void getAboutPageData({bool isFromSwipeRefresh = false}) {
    if (!isFromSwipeRefresh) {
      chargement(true);
    }
    chargement(true);
    AuthServiceApis.getAboutPageData().then((value) {
      chargement(false);
      aboutPages(value.data);
    }).onError((error, stackTrace) {
      chargement(false);
      toast(error.toString());
    });
  }
}

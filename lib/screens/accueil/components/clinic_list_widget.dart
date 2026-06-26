import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:clinique_n_patient/screens/clinique/model/clinics_res_modele.dart';
import 'package:clinique_n_patient/screens/accueil/components/quick_book_controleur.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../../utils/colors.dart';
import '../../../components/cached_image_widget.dart';
import '../../../utils/app_common.dart';

class ClinicListWidget extends StatelessWidget {
  final List<Clinic> listeCliniques;

  ClinicListWidget({super.key, required this.listeCliniques});

  final QuickBookController quickBookController = Get.find();

  @override
  Widget build(BuildContext context) {
    return AnimatedListView(
      shrinkWrap: true,
      itemCount: listeCliniques.length,
      padding: EdgeInsets.zero,
      physics: const AlwaysScrollableScrollPhysics(),
      itemBuilder: (ctx, index) {
        return GestureDetector(
          onTap: () {
            hideKeyboard(context);
            quickBookController.selectedClinicId.value = listeCliniques[index].id;
            quickBookController.clinicCont.text = listeCliniques[index].name;
            quickBookController.selectedService.value = quickBookController.clinicCont.text;
            quickBookController.selectedClinicData = listeCliniques[index];
            Get.back();
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: boxDecorationDefault(
              borderRadius: BorderRadius.circular(6),
              color: isDarkMode.value ? appScreenBackgroundDark : appScreenBackground,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CachedImageWidget(
                  url: listeCliniques[index].clinicImage,
                  height: 60,
                  width: 60,
                  fit: BoxFit.cover,
                  radius: 6,
                ),
                16.width,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(listeCliniques[index].name, style: boldTextStyle(size: 16, color: isDarkMode.value ? null : darkGrayTextColor)),
                    2.height,
                    Text(listeCliniques[index].description, style: primaryTextStyle(size: 12, color: dividerColor)),
                  ],
                ).expand(),
              ],
            ),
          ),
        ).visible(!quickBookController.chargement.value);
      },
    );
  }
}

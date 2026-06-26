import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart' hide MultipartFile;
import 'package:http/http.dart';

import 'package:clinique_n_patient/screens/autre_patient/model/other_patient_list_res.dart';
import 'package:nb_utils/nb_utils.dart';
import '../main.dart';
import '../models/base_response_modele.dart';
import '../network/network_utils.dart';
import '../screens/consultation/model/encounter_list_modele.dart';
import '../screens/auth/model/login_response.dart';
import '../screens/reservation/model/appointment_detail_res.dart';
import '../screens/reservation/model/appointment_invoice_res.dart';
import '../screens/reservation/model/appointment_status_modele.dart';
import '../screens/reservation/model/appointments_res_modele.dart';
import '../screens/reservation/model/doctor_review_res_modele.dart';
import '../screens/reservation/model/employee_review_data.dart';
import '../screens/reservation/model/encounter_detail_modele.dart';
import '../screens/reservation/model/save_booking_res.dart';
import '../screens/categorie/model/category_list_modele.dart';
import '../screens/clinique/model/clinic_detail_modele.dart';
import '../screens/clinique/model/clinic_gallery_modele.dart';
import '../screens/clinique/model/clinics_res_modele.dart';
import '../screens/medecin/model/doctor_detail_modele.dart';
import '../screens/medecin/model/doctor_list_res.dart';
import '../screens/accueil/model/system_service_res.dart';
import '../screens/incidents/model/incident_response_modele.dart';
import '../screens/service/model/service_detail_modele.dart';
import '../screens/service/model/service_list_modele.dart';
import '../screens/creneaux/appointment_slot_modele.dart';
import '../utils/api_end_points.dart';
import '../utils/app_common.dart';
import '../utils/constants.dart';

class CoreServiceApis {
  static Future<RxList<SystemService>> getSystemService({
    int page = 1,
    int perPage = 10,
    required List<SystemService> systemServiceList,
    Function(bool)? lastPageCallBack,
    int? categoryId,
  }) async {
    final String catId = (categoryId != null && categoryId != -1) ? '&category_id=$categoryId' : '';
    final systemServiceListRes = SystemServicesRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getSystemService}?per_page=$perPage&page=$page$catId",
        ),
      ),
    );
    if (page == 1) systemServiceList.clear();
    systemServiceList.addAll(systemServiceListRes.data);
    lastPageCallBack?.call(systemServiceListRes.data.length != perPage);
    return systemServiceList.obs;
  }

  static Future<RxList<CategoryElement>> getCategoryList({
    int page = 1,
    int perPage = 50,
    required List<CategoryElement> categories,
    Function(bool)? lastPageCallBack,
  }) async {
    final categoryListRes = CategoryListRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getCategoryList}?per_page=$perPage&page=$page",
        ),
      ),
    );
    if (page == 1) categories.clear();
    categories.addAll(categoryListRes.data);
    lastPageCallBack?.call(categoryListRes.data.length != perPage);
    return categories.obs;
  }

  static Future<RxList<EncounterElement>> getEncounterList({
    int page = 1,
    int perPage = 10,
    required List<EncounterElement> encounterList,
    Function(bool)? lastPageCallBack,
  }) async {
    final encounterListRes = EncounterListRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getEncounterList}?per_page=$perPage&page=$page",
        ),
      ),
    );
    if (page == 1) encounterList.clear();
    encounterList.addAll(encounterListRes.data);
    lastPageCallBack?.call(encounterListRes.data.length != perPage);
    return encounterList.obs;
  }

  static Future<RxList<ServiceElement>> getServiceList({
    int page = 1,
    int perPage = 10,
    required List<ServiceElement> listeServices,
    Function(bool)? lastPageCallBack,
    String search = "",
    String serviceType = "",
    String servicePriceMin = "",
    String servicePriceMax = "",
    int? categoryId,
    int? systemServiceId,
    int? clinicId,
    int? doctorId,
    int serviceId = -1,
    int isFeatures = -1,
    int isPopulars = -1,
    int enableAdvancePayment = -1,
    String allServices = "",
  }) async {
    final String servId = (!serviceId.isNegative && serviceId != 0) ? '&service_id=$serviceId' : '';
    final String catId = (categoryId != null && categoryId != -1) ? '&category_id=$categoryId' : '';
    final String clinicid = (clinicId != null && clinicId != -1) ? '&clinic_id=$clinicId' : '';
    final String sysServiceId = (systemServiceId != null && systemServiceId != -1) ? '&system_service_id=$systemServiceId' : '';
    final String docId = (doctorId != null && doctorId != -1) ? '&doctor_id=$doctorId' : '';
    final String searchService = search.isNotEmpty ? '&search=$search' : '';
    final String type = serviceType.isNotEmpty ? '&type=$serviceType' : '';
    final String priceMin = servicePriceMin.isNotEmpty ? '&is_price_min=$servicePriceMin' : '';
    final String priceMax = servicePriceMax.isNotEmpty ? '&is_price_max=$servicePriceMax' : '';
    final String isFeature = isFeatures != -1 ? '&is_features=$isFeatures' : '';
    final String isPopular = isPopulars != -1 ? '&is_popular=$isPopulars' : '';
    final String isEdvance = enableAdvancePayment != -1 ? '&is_enable_advance_payment=$enableAdvancePayment' : '';
    final String totalPage = allServices == 'all' ? 'all' : perPage.toString();

    final serviceListRes = ServiceListRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getServiceList}?per_page=$totalPage&page=$page$searchService$catId$sysServiceId$clinicid$docId$isFeature$type$priceMin$priceMax$isEdvance$isPopular$servId",
        ),
      ),
    );
    if (page == 1) listeServices.clear();
    listeServices.addAll(serviceListRes.data);
    lastPageCallBack?.call(serviceListRes.data.length != perPage);
    return listeServices.obs;
  }

  static Future<RxList<ServiceElement>> getDoctorServiceList({
    int page = 1,
    int perPage = 10,
    required List<ServiceElement> listeServices,
    Function(bool)? lastPageCallBack,
    int? doctorId,
    String search = "",
  }) async {
    final String docId = (doctorId != null && doctorId != -1) ? '&doctor_id=$doctorId' : '';
    final String searchService = search.isNotEmpty ? '&search=$search' : '';
    final doctorServiceListRes = ServiceListRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getServiceList}?per_page=$perPage&page=$page$docId$searchService",
        ),
      ),
    );
    if (page == 1) listeServices.clear();
    listeServices.addAll(doctorServiceListRes.data);
    lastPageCallBack?.call(doctorServiceListRes.data.length != perPage);
    return listeServices.obs;
  }

  static Future<ServiceDetailModel> getServiceDetail({required int serviceId}) async {
    return ServiceDetailModel.fromJson(
      await handleResponse(
        await buildHttpResponse(
          '${APIEndPoints.getServiceDetails}?service_id=$serviceId',
        ),
      ),
    );
  }

  static Future<ClinicDetailModel> getClinicDetails({required int clinicId}) async {
    return ClinicDetailModel.fromJson(
      await handleResponse(
        await buildHttpResponse(
          '${APIEndPoints.getClinicDetails}?clinic_id=$clinicId',
        ),
      ),
    );
  }

  static Future<DoctorDetailModel> getDoctorDetails({required int doctorId}) async {
    return DoctorDetailModel.fromJson(
      await handleResponse(
        await buildHttpResponse(
          '${APIEndPoints.getDoctorDetails}?doctor_id=$doctorId',
        ),
      ),
    );
  }

  static Future<RxList<Clinic>> getClinics({
    int page = 1,
    int perPage = 10,
    required List<Clinic> clinics,
    Function(bool)? lastPageCallBack,
    String servicePriceMin = "",
    String servicePriceMax = "",
    String search = '',
    int? serviceId,
    int? isPopulars = -1,
    int? clinicId,
  }) async {
    final String servId = (serviceId != null && serviceId != -1) ? '&service_id=$serviceId' : '';
    final String searchClinic = search.isNotEmpty ? '&search=$search' : '';
    final String isPopular = isPopulars != -1 ? '&is_popular=$isPopulars' : '';
    final String priceMin = servicePriceMin.isNotEmpty ? '&is_price_min=$servicePriceMin' : '';
    final String priceMax = servicePriceMax.isNotEmpty ? '&is_price_max=$servicePriceMax' : '';
    final String clinicid = (clinicId != null && clinicId != -1) ? '&clinic_id=$clinicId' : '';
    final clinicsRes = ClinicsRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getClinicList}?per_page=$perPage&page=$page$servId$searchClinic$priceMin$priceMax$clinicid$isPopular",
        ),
      ),
    );
    if (page == 1) clinics.clear();
    clinics.addAll(clinicsRes.data);
    lastPageCallBack?.call(clinicsRes.data.length != perPage);
    return clinics.obs;
  }

  static Future<RxList<GalleryData>> getClinicGalleryList({
    int page = 1,
    int perPage = 10,
    required List<GalleryData> galleryList,
    Function(bool)? lastPageCallBack,
    int clinicId = -1,
  }) async {
    final String clncId = clinicId != -1 ? '&clinic_id=$clinicId' : '';
    final galleryListRes = ClinicGalleryModel.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getClinicGallery}?per_page=$perPage&page=$page$clncId",
        ),
      ),
    );
    if (page == 1) galleryList.clear();
    galleryList.addAll(galleryListRes.data);
    lastPageCallBack?.call(galleryListRes.data.length != perPage);
    return galleryList.obs;
  }

  static Future<RxList<Doctor>> getDoctors({
    int page = 1,
    int perPage = 10,
    required List<Doctor> doctors,
    Function(bool)? lastPageCallBack,
    String? doctorRatingMin = '',
    String? doctorRatingMax = '',
    List? selectedServices = const [],
    String search = "",
    int clinicId = -1,
    int? serviceId,
    int? isPopulars = -1,
  }) async {
    final String clncId = clinicId != -1 ? '&clinic_id=$clinicId' : '';
    final String doctorMinRating = doctorRatingMin != '' ? '&is_rating_min=$doctorRatingMin' : '';
    final String doctorMaxRating = doctorRatingMax != '' ? '&is_rating_max=$doctorRatingMax' : '';
    final String searchDoctor = search.isNotEmpty ? '&search=$search' : '';
    final String isPopular = isPopulars != -1 ? '&is_popular=$isPopulars' : '';
    final String listServiceId = (selectedServices != null && selectedServices.isNotEmpty) ? '&service_id=${selectedServices.join(",")}' : '';

    final doctorListRes = DoctorListRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getDoctorList}?per_page=$perPage&page=$page$clncId$searchDoctor$isPopular$doctorMinRating$doctorMaxRating$listServiceId",
        ),
      ),
    );
    if (page == 1) doctors.clear();
    doctors.addAll(doctorListRes.data);
    lastPageCallBack?.call(doctorListRes.data.length != perPage);
    return doctors.obs;
  }

  static Future<RxList<String>> getTimeSlots({
    required RxList<String> slots,
    required String date,
    required int clinicId,
    required int doctorId,
    required int serviceId,
    RxString? messageHolder,
    RxBool? isHolidayHolder,
  }) async {
    final reponse = await buildHttpResponse(
      "${APIEndPoints.getTimeSlots}?appointment_date=$date&doctor_id=$doctorId&clinic_id=$clinicId&service_id=$serviceId",
    );

    // Analyser le corps directement pour éviter une exception sur status=false (jour férié)
    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body.trim());
    } catch (e) {
      // Retour au gestionnaire par défaut pour les erreurs non-JSON ou serveur
      await handleResponse(response); // lancera une exception
      return slots; // inaccessible
    }

    final timeSlotsRes = TimeSlotsRes.fromJson(body);
    slots(timeSlotsRes.slots);
    messageHolder?.call(timeSlotsRes.message.validate());
    isHolidayHolder?.call(timeSlotsRes.isHoliday);
    return slots;
  }

  static Future<void> bookServiceApi({required Map<String, dynamic> request, List<PlatformFile>? files, required VoidCallback onSuccess, required VoidCallback loaderOff}) async {
    final multiPartRequest = await getMultiPartRequest(APIEndPoints.saveBooking);
    multiPartRequest.fields.addAll(await getMultipartFields(val: request));

    if (files.validate().isNotEmpty) {
      multiPartRequest.files.addAll(await getMultipartImages(files: files.validate(), name: 'file_url'));
    }

    log("Multipart ${jsonEncode(multiPartRequest.fields)}");
    log("Multipart Files ${multiPartRequest.files.map((e) => e.filename)}");
    log("Multipart Extension ${multiPartRequest.files.map((e) => e.filename!.split(".").last)}");
    multiPartRequest.headers.addAll(buildHeaderTokens());

    await sendMultiPartRequest(
      multiPartRequest,
      onSuccess: (temp) async {
        log("Response: ${jsonDecode(temp)}");
        // toast(baseResponseModel.message, print: true);
        try {
          saveBookingRes(SaveBookingRes.fromJson(jsonDecode(temp)));
        } catch (e) {
          log('SaveBookingRes.fromJson E: $e');
        }
        onSuccess.call();
      },
      onError: (error) {
        toast(error.toString(), print: true);
        loaderOff.call();
      },
    );
  }

  static Future<RxList<AppointmentData>> getAppointmentList({
    int clinicId = -1,
    int doctorId = -1,
    String firstDate = "",
    String lastDate = "",
    int serviceID = -1,
    int categoryID = -1,
    String consolationType = "",
    String paymentStatus = "",
    String filterByStatus = '',
    String filterByService = '',
    int page = 1,
    String search = '',
    int perPage = Constants.perPageItem,
    required List<AppointmentData> appointments,
    Function(bool)? lastPageCallBack,
  }) async {
    final String clinId = !clinicId.isNegative && clinicId > 0 ? '&clinic_id=$clinicId' : '';
    final String docId = !doctorId.isNegative && doctorId > 0 ? '&doctor_id=$doctorId' : '';
    final String searchBooking = search.isNotEmpty ? '&search=$search' : '';
    String payStatus = paymentStatus.isNotEmpty ? '&payment_status=$paymentStatus' : '';
    if (paymentStatus == PaymentStatus.REFUNDED) {
      payStatus = '&payment_status=payment_refunded';
    }
    final String consolType = consolationType.isNotEmpty ? '&consultation_type=${consolationType.toLowerCase().removeAllWhiteSpace()}' : '';
    final String firstD = firstDate.isNotEmpty ? '&first_date=$firstDate' : '';
    final String lastD = lastDate.isNotEmpty ? '&last_date=$lastDate' : '';
    final String servId = serviceID > 0 ? '&service_id=$serviceID' : '';
    final String catId = !categoryID.isNegative && categoryID > 0 ? '&category_id=$categoryID' : '';
    String statusFilter = '';
    if (filterByStatus.isNotEmpty) {
      if (filterByStatus == AppointmentStatus.all.name) {
        statusFilter = '';
      } else if (filterByStatus == AppointmentStatus.upcoming.name) {
        final String status = '${filterByStatus}_appointment';
        statusFilter = '&$status';
      } else if (filterByStatus == AppointmentStatus.completed.name) {
        statusFilter = '&status=checkout';
      } else if (filterByStatus == AppointmentStatus.pending.name) {
        statusFilter = '&status=pending';
      } else if (filterByStatus == AppointmentStatus.cancelled.name.toLowerCase()) {
        statusFilter = '&status=cancelled';
      }
    } else {
      statusFilter = '';
    }
    final String serviceFilter = filterByService.isNotEmpty ? '&system_service_name=$filterByService' : '';
    final bookingRes = AppointmentListRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getAppointments}?page=$page&per_page=$perPage$statusFilter$serviceFilter$searchBooking$clinId$docId$payStatus$catId$servId$firstD$lastD$consolType",
        ),
      ),
    );
    if (page == 1) appointments.clear();
    appointments.addAll(bookingRes.data.validate());

    lastPageCallBack?.call(bookingRes.data.validate().length != perPage);

    return appointments.obs;
  }

  static Future<AppointmentDetailRes> getAppointmentDetail({
    required int appointmentId,
    String notifyId = "",
  }) async {
    final String notificationId = notifyId.trim().isNotEmpty ? '&notification_id=$notifyId' : '';
    return AppointmentDetailRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getAppointmentDetail}?appointment_id=$appointmentId$notificationId",
        ),
      ),
    );
  }

  static Future<Rx<AppointmentInvoiceResp>> appointmentInvoice(int appointmentId) async {
    final res = AppointmentInvoiceResp.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.downloadInvoice}?id=$appointmentId",
        ),
      ),
    );
    return res.obs;
  }

  static Future<EncounterDetailModel> getEncounterDetail({required int encounterId}) async {
    return EncounterDetailModel.fromJson(await handleResponse(await buildHttpResponse("${APIEndPoints.encounterDashboardDetail}?encounter_id=$encounterId")));
  }

  static Future<BaseResponseModel> updateStatus({required Map request, required int appointmentId}) async {
    return BaseResponseModel.fromJson(await handleResponse(await buildHttpResponse('${APIEndPoints.updateStatus}/$appointmentId', request: request, method: HttpMethodType.POST)));
  }

  static Future<BaseResponseModel> rescheduleBooking({required Map request}) async {
    return BaseResponseModel.fromJson(await handleResponse(await buildHttpResponse(APIEndPoints.rescheduleBooking, request: request, method: HttpMethodType.POST)));
  }

  static Future<BaseResponseModel> updateReview({required Map request}) async {
    return BaseResponseModel.fromJson(await handleResponse(await buildHttpResponse(APIEndPoints.saveRating, request: request, method: HttpMethodType.POST)));
  }

  static Future<BaseResponseModel> deleteReview({required int id}) async {
    return BaseResponseModel.fromJson(await handleResponse(await buildHttpResponse(APIEndPoints.deleteRating, request: {"id": id}, method: HttpMethodType.POST)));
  }

  static Future<RxList<DoctorReviewData>> getDoctorReviews({
    int page = 1,
    int perPage = Constants.perPageItem,
    required List<DoctorReviewData> reviewList,
    Function(bool)? lastPageCallBack,
    int doctorId = -1,
  }) async {
    final String docId = doctorId != -1 ? '&doctor_id=$doctorId' : '';
    final reviewRes = DoctorReviewRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.getRating}?per_page=$perPage&page=$page$docId",
        ),
      ),
    );
    if (page == 1) reviewList.clear();
    reviewList.addAll(reviewRes.reviewData);
    lastPageCallBack?.call(reviewRes.reviewData.length != perPage);
    return reviewList.obs;
  }

  //Payment
  static Future<BaseResponseModel> savePayment({required Map request}) async {
    return BaseResponseModel.fromJson(await handleResponse(await buildHttpResponse(APIEndPoints.savePayment, request: request, method: HttpMethodType.POST)));
  }

  //Incident

  static Future<RxList<Incident>> getIncidentList({
    required int page,
    int perPage = 10,
    required List<Incident> incidents,
    Function(bool)? lastPageCallBack,
  }) async {
    final res = IncidentResponse.fromJson(
      await handleResponse(
        await buildHttpResponse("${APIEndPoints.incidenceList}?per_page=$perPage&page=$page"),
      ),
    );

    if (page == 1) incidents.clear();
    incidents.addAll(res.data!.incidents);

    lastPageCallBack?.call(res.data!.incidents.length < perPage);
    return incidents.obs;
  }

  static Future<dynamic> addIncident({
    required String title,
    required String description,
    required String phoneCode,
    required String mobileNumber,
    required String email,
    File? imageFile,
    Function(dynamic)? onSuccess,
  }) async {
    final MultipartRequest multiPartRequest = await getMultiPartRequest(APIEndPoints.incidenceSave);

    // Ajouter les champs du formulaire
    multiPartRequest.fields['title'] = title;
    multiPartRequest.fields['description'] = description;
    multiPartRequest.fields['country_code'] = '+$phoneCode';
    multiPartRequest.fields['phone'] = mobileNumber;
    multiPartRequest.fields['email'] = email;

    // Joindre l'image si présente
    if (imageFile != null && imageFile.existsSync()) {
      multiPartRequest.files.add(await MultipartFile.fromPath('file_url', imageFile.path));
    }

    // Ajouter les en-têtes
    multiPartRequest.headers.addAll(buildHeaderTokens());

    // Envoyer la requête multipart
    await sendMultiPartRequest(
      multiPartRequest,
      onSuccess: (data) async {
        onSuccess?.call(data);
        toast(locale.value.successfullyAdded);
      },
      onError: (error) {
        throw error;
      },
    ).catchError((error) {
      throw error;
    });
  }

  static Future<BaseResponseModel> updateIncidentStatus({
    required int incidentId,
    required Map<String, dynamic> request,
  }) async {
    return BaseResponseModel.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.updateIncidentStatus}/$incidentId",
          request: request,
          method: HttpMethodType.POST,
        ),
      ),
    );
  }

  /// Récupérer la liste des autres patients
  static Future<RxList<UserData>> otherMemberPatientList({
    int page = 1,
    int perPage = 10,
    required List<UserData> memberList,
    Function(bool)? lastPageCallBack,
  }) async {
    final OtherPatientListRes memberListRes = OtherPatientListRes.fromJson(
      await handleResponse(
        await buildHttpResponse(
          "${APIEndPoints.otherMemberPatientList}?per_page=$perPage&page=$page",
        ),
      ),
    );
    if (page == 1) memberList.clear();
    memberList.addAll(memberListRes.data);
    lastPageCallBack?.call(memberListRes.data.length != perPage);
    return memberList.obs;
  }

  /// Ajouter/Mettre à jour la liste des autres patients
  static Future<BaseResponseModel> addUpdateOtherPatientApi({
    required Map<String, dynamic> request,
    File? profileImage,
  }) async {
    return BaseResponseModel.fromJson(
      await buildMultiPartResponse(
        endPoint: APIEndPoints.addPatient,
        request: request,
        fileKey: UserKeys.profileImage,
        files: profileImage != null ? [profileImage] : [],
      ),
    );
  }

  static Future<BaseResponseModel> deleteMember({required int memberId}) async {
    return BaseResponseModel.fromJson(
      await handleResponse(
        await buildHttpResponse(
          '${APIEndPoints.deleteOtherMember}/$memberId',
          method: HttpMethodType.POST,
        ),
      ),
    );
  }
}

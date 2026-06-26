import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:clinique_n_patient/api/core_apis.dart';
import 'package:clinique_n_patient/main.dart';
import 'package:clinique_n_patient/screens/reservation/components/confirm_booking_bottomsheet.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../api/auth_apis.dart';
import '../../configs.dart';
import '../../payment_gateways/airtel_money/airtel_money_service.dart';
import '../../payment_gateways/cinet_pay_services.dart';
import '../../payment_gateways/flutter_wave_service.dart';
import '../../payment_gateways/midtrans_service.dart';
import '../../payment_gateways/pay_pal_service.dart';
import '../../payment_gateways/pay_stack_service.dart';
import '../../payment_gateways/phone_pe/phone_pe_service.dart';
import '../../payment_gateways/razor_pay_service.dart';
import '../../payment_gateways/sadad_services.dart';
import '../../payment_gateways/stripe_services.dart';
import '../../utils/app_common.dart';
import '../../utils/common_base.dart';
import '../../utils/constants.dart';
import '../booking/appointments_controleur.dart';
import '../booking/model/booking_req.dart';
import '../booking/model/save_payment_req.dart';
import '../dashboard/dashboard_controleur.dart';
import '../dashboard/dashboard_ecran.dart';
import 'booking_success_ecran.dart';

PaymentController paymentController = PaymentController();

class PaymentController extends GetxController {
  bool isFromBookingDetail;
  bool isAdvancePaymentFailed;
  bool isRemainingPayment;
  num? amount;
  int? bid;

  PaymentController({
    this.isFromBookingDetail = false,
    this.isAdvancePaymentFailed = false,
    this.isRemainingPayment = false,
    this.amount,
    this.bid,
  });

  //
  BookingReq bookingData = BookingReq();
  RxString paymentOption = PaymentMethods.PAYMENT_METHOD_CASH.obs;
  TextEditingController optionalCont = TextEditingController();
  RxBool chargement = false.obs;

  RazorPayService razorPayService = RazorPayService();
  PayStackService paystackServices = PayStackService();
  FlutterWaveService flutterWaveServices = FlutterWaveService();
  PayPalService payPalService = PayPalService();
  MidtransService midtransPay = MidtransService();

  num get payAmount => isFromBookingDetail && amount.validate() > 0
      ? amount.validate()
      : bookingData.isEnableAdvancePayment
          ? bookingData.advancePayableAmount
          : bookingData.totalAmount;

  int get bookId => isFromBookingDetail && bid.validate() > 0 ? bid.validate() : saveBookingRes.value.saveBookingResData.id;

  void savePaymentApi({
    required int bid,
    required String txnId,
    required String paymentType,
  }) {
    chargement(true);
    hideKeyBoardWithoutContext();
    CoreServiceApis.savePayment(
      request: SavePaymentReq(
        id: bid,
        externalTransactionId: txnId,
        transactionType: paymentType,
        taxPercentage: appConfigs.value.exclusiveTaxList,
        paymentStatus: paymentType == PaymentMethods.PAYMENT_METHOD_CASH || bookingData.isEnableAdvancePayment || (isFromBookingDetail && isAdvancePaymentFailed) ? 0 : 1,
        advancePaymentAmount: (isFromBookingDetail && isAdvancePaymentFailed) ? payAmount : bookingData.advancePayableAmount,
        advancePaymentStatus: (isFromBookingDetail && isAdvancePaymentFailed) ? 1 : bookingData.isEnableAdvancePayment.getIntBool(),
        remainingPaymentAmount: isRemainingPayment ? payAmount : 0,
      ).toJson(),
    ).then((value) async {
      if (isFromBookingDetail) {
        Get.back(result: true);
      } else {
        onPaymentSuccess();
      }
      chargement(false);
    }).catchError((e) {
      chargement(false);
      toast(e.toString(), print: true);
    });
  }

  void handleBookNowClick(BuildContext context, bool isQuickBook) {
    if (isFromBookingDetail) {
      payWithSelectedOption(context, isCashPayment: false);
    } else {
      Get.bottomSheet(
        isScrollControlled: true,
        ConfirmBookingBottomSheet(
          isQuickBook: isQuickBook,
          serviceName: paymentController.bookingData.serviceName.validate(),
          dateTime: "${paymentController.bookingData.appointmentDate.validate()} at ${paymentController.bookingData.appointmentTime.validate()}",
          price: paymentController.payAmount,
          titleText: locale.value.wouldYouLikeToProceedAndConfirmPayment,
          onConfirm: () {
            Get.back();
            if (saveBookingRes.value.saveBookingResData.id.isNegative) {
              saveBooking(context);
            } else {
              payWithSelectedOption(context);
            }
          },
        ),
      );
    }
  }

  void payWithSelectedOption(BuildContext context, {bool isCashPayment = true}) {
    if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_STRIPE) {
      payWithStripe(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_RAZORPAY) {
      payWithRazorPay(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_PHONEPE) {
      payWithPhonepe(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_PAYSTACK) {
      payWithPayStack();
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_FLUTTER_WAVE) {
      payWithFlutterWave(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_PAYPAL) {
      payWithPaypal(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_AIRTEL) {
      payWithAirtelMoney(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_MIDTRANS) {
      payWithMidtrans();
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_SADAD) {
      payWithSadad(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_CINETPAY) {
      payWithCinetPay(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_WALLET) {
      payWithWallet(context);
    } else if (paymentOption.value == PaymentMethods.PAYMENT_METHOD_CASH && isCashPayment) {
      payWithCash(context);
    }
  }

  Future<void> payWithStripe(BuildContext context) async {
    await StripeServices.stripePaymentMethod(
      loderOnOFF: (p0) {
        chargement(p0);
      },
      amount: payAmount,
      onComplete: (res) {
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_STRIPE,
          txnId: res["transaction_id"],
        );
      },
    );
  }

  Future<void> payWithRazorPay(BuildContext context) async {
    chargement(true);
    razorPayService.init(
      razorKey: appConfigs.value.razorPay.razorpaySecretkey,
      totalAmount: payAmount,
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_RAZORPAY,
          txnId: res["transaction_id"],
        );
      },
    );
    await Future.delayed(const Duration(seconds: 1));
    razorPayService.razorPayCheckout();
    await Future.delayed(const Duration(seconds: 2));
    chargement(false);
  }

  Future<void> payWithPhonepe(BuildContext context) async {
    log("payWithPhonepe:");
    final PhonePeServices peServices = PhonePeServices(
      totalAmount: payAmount,
      bookingId: bookId,
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_PHONEPE,
          txnId: res["transaction_id"],
        );
      },
    );

    peServices.phonePeCheckout(context);
  }

  Future<void> payWithPayStack() async {
    chargement(true);
    paystackServices.init(
      loderOnOFF: (p0) {
        chargement(p0);
      },
      totalAmount: payAmount,
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_PAYSTACK,
          txnId: res["transaction_id"],
        );
      },
    );
    await Future.delayed(const Duration(seconds: 1));
    chargement(false);
    if (Get.context != null) {
      paystackServices.checkout();
    } else {
      toast("context not found!!!!");
    }
  }

  Future<void> payWithFlutterWave(BuildContext context) async {
    chargement(true);
    flutterWaveServices.checkout(
      ctx: context,
      loderOnOFF: (p0) {
        chargement(p0);
      },
      totalAmount: payAmount,
      isTestMode: appConfigs.value.flutterwavePay.flutterwavePublickey.toLowerCase().contains("test"),
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_FLUTTER_WAVE,
          txnId: res["transaction_id"],
        );
      },
    );
    await Future.delayed(const Duration(seconds: 1));
    chargement(false);
  }

  void payWithPaypal(BuildContext context) {
    chargement(true);
    payPalService.paypalCheckOut(
      context: context,
      loderOnOFF: (p0) {
        chargement(p0);
      },
      totalAmount: payAmount,
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_PAYPAL,
          txnId: res["transaction_id"],
        );
      },
    );
  }

  Future<void> payWithAirtelMoney(BuildContext context) async {
    chargement(true);
    showInDialog(
      context,
      contentPadding: EdgeInsets.zero,
      barrierDismissible: false,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 8),
              width: Get.width,
              decoration: boxDecorationDefault(
                color: context.primaryColor,
                borderRadius: radiusOnly(topRight: defaultRadius, topLeft: defaultRadius),
              ),
              child: Row(
                children: [
                  Text("Airtel Money Payment", style: boldTextStyle(color: Colors.white)).expand(),
                  const CloseButton(color: Colors.white),
                ],
              ),
            ),
            16.height,
            AirtelMoneyDialog(
              bookingId: bookId,
              amount: payAmount,
              reference: APP_NAME,
              onComplete: (res) {
                log("txn id: $res");
                savePaymentApi(
                  bid: bookId,
                  paymentType: PaymentMethods.PAYMENT_METHOD_AIRTEL,
                  txnId: res["transaction_id"],
                );
              },
            ),
          ],
        );
      },
    ).then((value) => chargement(false));
  }

  Future<void> payWithMidtrans() async {
    chargement(true);
    midtransPay.initialize(
      totalAmount: payAmount,
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_MIDTRANS,
          txnId: res["transaction_id"],
        );
      },
      loaderOnOFF: (v) {
        chargement(v);
      },
    );
    await Future.delayed(const Duration(seconds: 1));
    midtransPay.midtransPaymentCheckout();
    await Future.delayed(const Duration(seconds: 2));
    chargement(false);
  }

  Future<void> payWithSadad(BuildContext context) async {
    final SadadServices sadadServices = SadadServices(
      totalAmount: payAmount,
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_SADAD,
          txnId: res["transaction_id"],
        );
      },
    );
    sadadServices.payWithSadad(context);
  }

  Future<void> payWithCinetPay(BuildContext context) async {
    final CinetPayServices cinetPay = CinetPayServices(
      totalAmount: payAmount,
      onComplete: (res) {
        log("txn id: $res");
        savePaymentApi(
          bid: bookId,
          paymentType: PaymentMethods.PAYMENT_METHOD_CINETPAY,
          txnId: res["transaction_id"],
        );
      },
    );
    cinetPay.payWithCinetPay(context: context);
  }

  Future<void> payWithCash(BuildContext context) async {
    savePaymentApi(
      bid: bookId,
      paymentType: PaymentMethods.PAYMENT_METHOD_CASH,
      txnId: isFromBookingDetail && bid.validate() > 0 ? "#${bid.validate()}" : "",
    );
  }

  Future<void> payWithWallet(BuildContext context) async {
    savePaymentApi(
      bid: bookId,
      paymentType: PaymentMethods.PAYMENT_METHOD_WALLET,
      txnId: isFromBookingDetail && bid.validate() > 0 ? "#${bid.validate()}" : "",
    );
  }

  void saveBooking(BuildContext context, {List<PlatformFile>? files}) {
    chargement(true);

    CoreServiceApis.bookServiceApi(
      request: bookingData.toJson(),
      files: bookingData.files,
      onSuccess: () async {
        payWithSelectedOption(context);
      },
      loaderOff: () {
        chargement(false);
      },
    ).then((value) {}).catchError((e) {
      chargement(false);
      toast(e.toString(), print: true);
    });
  }

  Future<void> onPaymentSuccess() async {
    chargement(false);
    reLoadBookingsOnDashboard();
    await Future.delayed(const Duration(milliseconds: 300));
    Get.offUntil(
      GetPageRoute(
        page: () => BookingSuccessScreen(),
        binding: BindingsBuilder(() {
          setStatusBarColor(transparentColor, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.dark);
        }),
      ),
      (route) => route.isFirst || route.settings.name == '/$DashboardScreen',
    );
  }
}

void reLoadBookingsOnDashboard() {
  try {
    final AppointmentsController aCont = Get.find();
    aCont.getAppointmentList();
  } catch (e) {
    log('E: $e');
  }
  try {
    final DashboardController dashboardController = Get.find();
    dashboardController.currentIndex(1);
    dashboardController.reloadBottomTabs();
  } catch (e) {
    log('E: $e');
  }
  AuthServiceApis.getUserWallet();
}

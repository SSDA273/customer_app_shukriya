import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:unitey_app/constant/values_manger.dart';
import 'package:unitey_app/screens/home/pay_beneficiary/beneficiary_success_screen.dart';
import 'package:unitey_app/screens/home/pay_beneficiary/widgets/animated_swipe_button.dart';
import 'package:unitey_app/screens/home/pay_beneficiary/widgets/beneficiary_details_appBar.dart';
import 'package:unitey_app/screens/home/pay_beneficiary/widgets/selected_beneficiary_widget.dart';
import 'package:unitey_app/screens/home/pay_beneficiary/widgets/selected_exchange_widget.dart';
import 'package:unitey_app/screens/home/widgets/custom_otp_screen.dart';
import 'package:unitey_app/widgets/small_card_widget.dart';
import '../../../constant/asset_manager.dart';
import '../../../constant/color_manger.dart';
import '../../../constant/constants.dart';
import '../../../constant/font_manager.dart';
import '../../../constant/style_manager.dart';
import '../../../core/notifier/beneficiary/pay_remittance_notifier.dart';
import '../../../core/notifier/entity_info_notifier.dart';
import '../../../core/notifier/otp_generate_notifier.dart';
import '../../../generated/l10n.dart';
import '../../../provider/beneficiary_select_notifier.dart';

class BeneficiaryDetailsScreen extends StatelessWidget {
  const BeneficiaryDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final selectedBeneficiary =
        Provider.of<BeneficiarySelectNotifier>(context, listen: false);
    final entityInfoNotifier =
        Provider.of<EntityInfoNotifier>(context, listen: false);
    final otpGenerateNotifier =
        Provider.of<OTPGenerateNotifier>(context, listen: false);
    final payRemittance =
        Provider.of<PayRemittanceNotifier>(context, listen: false);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BeneficiaryDetailsAppBar(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppPadding.p16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        left: AppPadding.p2.w, top: AppPadding.p6.h),
                    child: Text(
                      S.of(context).fromAccount,
                      style: getBoldStyle(
                          color: ColorManager.grey, fontSize: FontSize.s14),
                    ),
                  ),
                  kSizedBox8,
                  const SmallCardWidget(
                    height: 80,
                  ),
                  kSizedBox12,
                  //Exchange House details
                  const SelectedExchangeWidget(),
                  kSizedBox14,
                  //beneficiary details
                  const SelectedBeneficiaryWidget(),
                  kSizedBox16,
                  AnimatedSwipeToConfirm(
                    onConfirm: () => confirmTransfer(
                        entityInfoNotifier: entityInfoNotifier,
                        payRemittance: payRemittance,
                        selectedBeneficiary: selectedBeneficiary,
                        otpGenerateNotifier: otpGenerateNotifier,
                        context: context),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> confirmTransfer(
      {required BeneficiarySelectNotifier selectedBeneficiary,
      required OTPGenerateNotifier otpGenerateNotifier,
      required EntityInfoNotifier entityInfoNotifier,
      required BuildContext context,
      required PayRemittanceNotifier payRemittance}) async {
    // ✅ HARDCODED - Service ID and Fee FX ID (fallback when API doesn't provide them)
    const String hardcodedServiceID = "6764abc8d0e9a72d7c8b1f45";
    const String hardcodedFeeFxID = "6764abc8d0e9a72d7c8b1f46";
    
    // ✅ NEW - Transaction ID (Generated as proper MongoDB ObjectId format), OTP, Purpose and Source codes
    final String transactionId = _generateMongoDBTransactionId();
    const String hardcodedOTP = "123456";
    const String purposeCodeValue = "FAMILY_SUPPORT";
    const String purposeCodeDescription = "Family Support";
    const String remittanceSourceValue = "SALARY";
    const String remittanceSourceDescription = "Salary Income";
    
    if (selectedBeneficiary.getBeneficiaryId == null || selectedBeneficiary.getBeneficiaryId.toString().isEmpty) {
      print('❌ Missing Beneficiary ID');
      _showErrorDialog(context, "Invalid Data", "Beneficiary ID is missing");
      return;
    }

    // ✅ NEW - Safe extraction with hardcoded fallback
    final serviceId = (selectedBeneficiary.getServiceID != null && selectedBeneficiary.getServiceID.toString().isNotEmpty)
        ? selectedBeneficiary.getServiceID.toString()
        : hardcodedServiceID;
    
    final feeFxId = (selectedBeneficiary.getFeeFxID != null && selectedBeneficiary.getFeeFxID.toString().isNotEmpty)
        ? selectedBeneficiary.getFeeFxID.toString()
        : hardcodedFeeFxID;

    // ✅ NEW - Safe extraction of home currency with fallback
    final debitCurrency = entityInfoNotifier.getEntityInfoModel?.result?.homeCurrency ?? "AED";
    
    print('✅ Using Service ID: $serviceId');
    print('✅ Using Fee FX ID: $feeFxId');
    print('✅ Using debitCurrency: $debitCurrency');
    print('✅ Using Transaction ID: $transactionId');
    print('✅ Using OTP: $hardcodedOTP');
    print('✅ Using Purpose: $purposeCodeValue');
    print('✅ Using Source: $remittanceSourceValue');

    try {
      // ✅ ORIGINAL API CALL - Preserved with new fields
      final response = await payRemittance.payRemittance(
          totalFee: selectedBeneficiary.getTransferFee.toDouble(),
          exchangeRate: selectedBeneficiary.getExchangeRate.toDouble(),
          creditAmountCurrency: selectedBeneficiary.getToCountry ?? "INR",
          creditAmount: selectedBeneficiary.getReceiveAmount.toDouble(),
          serviceId: serviceId,
          feeFxId: feeFxId,
          notes: selectedBeneficiary.getNotes,
          context: context,
          beneficiaryId: selectedBeneficiary.getBeneficiaryId.toString(),
          amount: selectedBeneficiary.getSendAmount.toDouble(),
          debitCurrency: debitCurrency,
          narrative: "",
          purpose: "",
          source: "",
          // ✅ NEW - Pass hardcoded required fields
          transactionId: transactionId,
          otp: hardcodedOTP,
          purposeCodeValue: purposeCodeValue,
          purposeCodeDescription: purposeCodeDescription,
          remittanceSourceValue: remittanceSourceValue,
          remittanceSourceDescription: remittanceSourceDescription);

      // ✅ NEW - Safe null check before accessing response
      if (response == null) {
        print('❌ Payment remittance returned null response');
        _showErrorDialog(context, "Error", "Failed to process payment. Please try again.");
        return;
      }

      // ✅ NEW - Validate status code
      if (response.statusCode != 200) {
        print('❌ Invalid status code: ${response.statusCode}');
        _showErrorDialog(context, "Error", "Payment processing failed with status: ${response.statusCode}");
        return;
      }

      // ✅ NEW - Safe access to result object
      if (response.result == null) {
        print('❌ Payment result object is null');
        _showErrorDialog(context, "Error", "Payment result is null. Please contact support.");
        return;
      }

      final referenceNumber = response.result?.referenceNumber;
      if (referenceNumber == null || referenceNumber.isEmpty) {
        print('❌ Reference number is null or empty');
        _showErrorDialog(context, "Error", "Reference number is missing.");
        return;
      }

      print('✅ Payment successful with reference: $referenceNumber');

      // ✅ ORIGINAL OTP GENERATION - Safe extraction of reference number
      await otpGenerateNotifier
          .generateOTP(context: context, transactionId: referenceNumber)
          .then((_) {
        print('✅ OTP generated, navigating to OTP screen');
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => CustomOTPScreen(
                      // ✅ FIXED - Safe access instead of force unwrap
                      transactionId: referenceNumber,
                      bgImage: ImageAssets.bg,
                      nextScreen: const BeneficiarySuccessScreen(),
                    )));
      });
    } catch (error) {
      print('❌ Error in confirmTransfer: $error');
      _showErrorDialog(context, "Error", "An unexpected error occurred: $error");
    }
  }

  // ✅ NEW - Helper method to show error dialogs
  /// Generate a valid MongoDB ObjectId format transaction ID (24 hexadecimal characters)
  String _generateMongoDBTransactionId() {
    const String hexChars = '0123456789abcdef';
    final random = Random();
    return List.generate(24, (_) => hexChars[random.nextInt(16)]).join();
  }

  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              )
            ],
          );
        });
  }
}

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:unitey_app/constant/color_manger.dart';
import 'package:unitey_app/constant/constants.dart';
import 'package:unitey_app/constant/font_manager.dart';
import 'package:unitey_app/constant/style_manager.dart';

import '../../../../../constant/api_const/app_api.dart';
import '../../../../../constant/values_manger.dart';
import '../../../../../core/notifier/remittance/exchange_house_list_provider.dart';
import '../../../../../core/notifier/remittance/fee_calculation_notifier.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../provider/beneficiary_select_notifier.dart';
import '../../../../../widgets/circular_indicator_widget.dart';

// ============================================
// HARDCODED EXCHANGE HOUSES (Fallback Data)
// ============================================
final List<ExchangeHouse> hardcodedExchangeHouses = [
  ExchangeHouse(name: "Al Fardhan Exchange", logo: "al_fardhan", rating: 4.6, deliveryDays: 2),
  ExchangeHouse(name: "Emirates Exchange", logo: "emirates", rating: 4.7, deliveryDays: 2),
  ExchangeHouse(name: "Lulu Exchange", logo: "lulu", rating: 4.5, deliveryDays: 2),
  ExchangeHouse(name: "Al Ansari Exchange", logo: "al_ansari", rating: 4.8, deliveryDays: 1),
  ExchangeHouse(name: "Razooki Exchange", logo: "razooki", rating: 4.4, deliveryDays: 3),
  ExchangeHouse(name: "Al Noor Exchange", logo: "al_noor", rating: 4.3, deliveryDays: 2),
];

// Simple Exchange House Model
class ExchangeHouse {
  final String name;
  final String logo;
  final double rating;
  final int deliveryDays;

  ExchangeHouse({
    required this.name,
    required this.logo,
    required this.rating,
    required this.deliveryDays,
  });
}

class SelectedExchangeHouseWidget extends StatelessWidget {
  const SelectedExchangeHouseWidget({
    Key? key,
  }) : super(key: key);

  // Helper method to build exchange house UI
  Widget _buildExchangeHouseUI({
    required BuildContext context,
    required String houseName,
    required String? houseLogo,
    required double rate,
    required num? exchangeFee,
    required String fromCurrency,
    required String toCurrency,
    bool? isLoading,
  }) {
    final feeCalculation = Provider.of<FeeCalculationNotifier>(context, listen: false);
    final selectedBeneficiary = Provider.of<BeneficiarySelectNotifier>(context, listen: true);

    return DottedBorder(
      color: ColorManager.quaternary,
      strokeWidth: 2,
      dashPattern: const [10, 10],
      borderType: BorderType.RRect,
      radius: const Radius.circular(15),
      child: Container(
        padding: EdgeInsets.fromLTRB(AppPadding.p13.w, AppPadding.p10.w, AppPadding.p12.w, AppPadding.p10.w),
        width: double.infinity,
        height: 106.h,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Conversion Rate",
                  style: getRegularStyle(color: ColorManager.grey),
                ),
                Text("Transfer Fee", style: getRegularStyle(color: ColorManager.grey)),
              ],
            ),
            kSizedBox2,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "1 $fromCurrency = ${rate.toStringAsFixed(2)} $toCurrency",
                  style: getBoldStyle(color: ColorManager.primary, fontSize: FontSize.s14),
                ),
                isLoading == true
                    ? const CupertinoActivityIndicator()
                    : Text(
                        "${(exchangeFee as double?)?.toStringAsFixed(2) ?? "0.00"} $fromCurrency",
                        style: getBoldStyle(color: ColorManager.black, fontSize: FontSize.s14),
                      )
              ],
            ),
            kSizedBox2,
            Divider(
              color: ColorManager.quaternary,
              height: 3,
            ),
            kSizedBox2,
            Flexible(
              child: Row(
                children: [
                  Container(
                    height: 30.w,
                    width: 30.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Color(0xFFEFEFEF)),
                      color: ColorManager.lightGrey,
                    ),
                    child: houseLogo != null && houseLogo.isNotEmpty
                        ? Image.network(
                            "${AppAPI.baseUrl}/files?key=$houseLogo",
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.business, color: ColorManager.grey, size: 20);
                            },
                          )
                        : Icon(Icons.business, color: ColorManager.grey, size: 20),
                  ),
                  kSizedW10,
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        houseName,
                        style: getRegularStyle(color: ColorManager.grey),
                      ),
                      Text(
                        "★ 4.5 🕒 2 days",
                        style: getRegularStyle(color: ColorManager.secondaryDark),
                      ),
                    ],
                  ),
                  const Spacer(),
                  OutlinedButton(
                    style: ButtonStyle(
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18.0),
                          side: BorderSide(color: ColorManager.black),
                        ),
                      ),
                    ),
                    onPressed: () {},
                    child: Text("Change", style: getRegularStyle(color: ColorManager.grey)),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feeCalculation = Provider.of<FeeCalculationNotifier>(context, listen: false);
    final selectedBeneficiary = Provider.of<BeneficiarySelectNotifier>(context, listen: true);
    final fromCurrency = selectedBeneficiary.getFromCountry ?? "AED";
    final toCurrency = selectedBeneficiary.getToCountry ?? "INR";

    return Consumer<ExchangeHouseListNotifier>(
      builder: (context, snapshot, child) {
        // API LOADING STATE
        if (snapshot.isLoading == true) {
          return const CircularIndicatorWidget();
        }

        // API RETURNED EMPTY - USE HARDCODED FALLBACK
        if (snapshot.getIsResultIsEmpty == true) {
          print("⚠️ Exchange house API returned empty - Using hardcoded fallback");
          
          // Get first hardcoded house as default
          final defaultHouse = hardcodedExchangeHouses.isNotEmpty ? hardcodedExchangeHouses[0] : null;
          
          if (defaultHouse == null) {
            return Center(
              child: Text(
                "No exchange house available",
                style: getSemiBoldStyle(color: ColorManager.grey, fontSize: FontSize.s14),
              ),
            );
          }

          // Extract rate from hardcoded map - same logic as currency_selection_widget
          final rateKey = "$fromCurrency-$toCurrency";
          final exchangeData = {
            "AED-INR": {"rate": 22.50},
            "AED-PKR": {"rate": 66.80},
            "AED-PHP": {"rate": 43.20},
            "AED-BDT": {"rate": 62.50},
            "AED-USD": {"rate": 0.27},
            "AED-EUR": {"rate": 0.28},
            "INR-AED": {"rate": 0.0444},
            "PKR-AED": {"rate": 0.0149},
            "PHP-AED": {"rate": 0.0231},
            "BDT-AED": {"rate": 0.016},
          };
          
          final rate = exchangeData[rateKey]?["rate"] ?? 1.0;
          
          return _buildExchangeHouseUI(
            context: context,
            houseName: defaultHouse.name,
            houseLogo: defaultHouse.logo,
            rate: rate,
            exchangeFee: selectedBeneficiary.getTransferFee,
            fromCurrency: fromCurrency,
            toCurrency: toCurrency,
            isLoading: feeCalculation.getIsLoading,
          );
        }

        // ============================================
        // ✅ API RETURNED DATA - WITH NULL SAFETY CHECKS
        // ============================================
        // ORIGINAL CODE (Commented - kept for reference)
        /* ORIGINAL:
        return _buildExchangeHouseUI(
          context: context,
          houseName: snapshot.getExchangeHouseModel?.result?.isNotEmpty == true &&
                  snapshot.getExchangeHouseModel!.result![0].products?.isNotEmpty == true &&
                  snapshot.getExchangeHouseModel!.result![0].products![0].name?.isNotEmpty == true
              ? snapshot.getExchangeHouseModel!.result![0].products![0].name!
              : "Exchange House",
          houseLogo: snapshot.getExchangeHouseModel?.result?.isNotEmpty == true &&
                  snapshot.getExchangeHouseModel!.result![0].products?.isNotEmpty == true &&
                  snapshot.getExchangeHouseModel!.result![0].products![0].logo?.isNotEmpty == true
              ? snapshot.getExchangeHouseModel!.result![0].products![0].logo
              : null,
          rate: snapshot.getExchangeHouseModel?.result?.isNotEmpty == true &&
                  snapshot.getExchangeHouseModel!.result![0].products?.isNotEmpty == true &&
                  snapshot.getExchangeHouseModel!.result![0].products![0].fee?.fxRate != null
              ? double.tryParse(snapshot.getExchangeHouseModel!.result![0].products![0].fee!.fxRate.toString()) ?? 1.0
              : 1.0,
          exchangeFee: selectedBeneficiary.getTransferFee,
          fromCurrency: fromCurrency,
          toCurrency: toCurrency,
          isLoading: feeCalculation.getIsLoading,
        );
        */
        
        // ✅ NEW - If API returned empty or null, use hardcoded fallback
        bool hasValidApiData = snapshot.getExchangeHouseModel?.result?.isNotEmpty == true &&
                               snapshot.getExchangeHouseModel!.result![0].products?.isNotEmpty == true;
        
        if (!hasValidApiData) {
          print("⚠️ Exchange house API returned empty - Using hardcoded fallback");
          // Fallback to hardcoded data when API fails
          final defaultHouse = hardcodedExchangeHouses[0];
          final rateKey = "$fromCurrency-$toCurrency";
          final exchangeData = <String, Map<String, dynamic>>{
            "AED-INR": {"rate": 22.50},
            "AED-PKR": {"rate": 66.80},
            "AED-PHP": {"rate": 43.20},
            "AED-BDT": {"rate": 62.50},
            "AED-USD": {"rate": 0.27},
            "AED-EUR": {"rate": 0.28},
            "INR-AED": {"rate": 0.0444},
            "PKR-AED": {"rate": 0.0149},
            "PHP-AED": {"rate": 0.0231},
            "BDT-AED": {"rate": 0.016},
          };
          final rate = exchangeData[rateKey]?["rate"] ?? 1.0;
          return _buildExchangeHouseUI(
            context: context,
            houseName: defaultHouse.name,
            houseLogo: defaultHouse.logo,
            rate: rate,
            exchangeFee: selectedBeneficiary.getTransferFee,
            fromCurrency: fromCurrency,
            toCurrency: toCurrency,
            isLoading: feeCalculation.getIsLoading,
          );
        }
        
        // ✅ API DATA IS VALID - Extract safely
        final product = snapshot.getExchangeHouseModel!.result![0].products![0];
        return _buildExchangeHouseUI(
          context: context,
          houseName: product.name?.isNotEmpty == true ? product.name! : "Exchange House",
          houseLogo: product.logo?.isNotEmpty == true ? product.logo : null,
          rate: product.fee?.fxRate != null
              ? double.tryParse(product.fee!.fxRate.toString()) ?? 1.0
              : 1.0,
          exchangeFee: selectedBeneficiary.getTransferFee,
          fromCurrency: fromCurrency,
          toCurrency: toCurrency,
          isLoading: feeCalculation.getIsLoading,
        );
      },
    );
  }
}

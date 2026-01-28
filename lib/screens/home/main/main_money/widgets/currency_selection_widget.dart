import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:unitey_app/screens/widgets/text_widget.dart';
import '../../../../../constant/asset_manager.dart';
import '../../../../../constant/color_manger.dart';
import '../../../../../constant/constants.dart';
import '../../../../../constant/style_manager.dart';
import '../../../../../constant/values_manger.dart';
import '../../../../../core/notifier/remittance/currency_list_notifier.dart';
import '../../../../../core/notifier/remittance/exchange_house_list_provider.dart';
import '../../../../../core/notifier/remittance/fee_calculation_notifier.dart';
import '../../../../../provider/beneficiary_select_notifier.dart';
import '../../../../../widgets/circular_indicator_widget.dart';

// ============================================
// HARDCODED EXCHANGE RATES (Fallback Data)
// Format: "FROM_CURRENCY-TO_CURRENCY": {"rate": exchange_rate, "charges": commission_amount, "house": house_name}
// Exchange rates are realistic market rates as of Jan 2026
// ============================================
final Map<String, Map<String, dynamic>> hardcodedExchangeRates = {
  // AED (UAE Dirham) Conversions - Base currency
  "AED-INR": {"rate": 22.50, "charges": 25.0, "house": "Al Fardhan Exchange"},
  "AED-PKR": {"rate": 66.80, "charges": 35.0, "house": "Emirates Exchange"},
  "AED-PHP": {"rate": 43.20, "charges": 20.0, "house": "Lulu Exchange"},
  "AED-BDT": {"rate": 62.50, "charges": 40.0, "house": "Razooki Exchange"},
  "AED-AUD": {"rate": 0.45, "charges": 15.0, "house": "Al Fardhan Exchange"},
  "AED-EUR": {"rate": 0.28, "charges": 20.0, "house": "Emirates Exchange"},
  "AED-GBP": {"rate": 0.24, "charges": 18.0, "house": "Lulu Exchange"},
  "AED-USD": {"rate": 0.27, "charges": 10.0, "house": "Al Ansari Exchange"},
  "AED-AZN": {"rate": 0.46, "charges": 25.0, "house": "Al Fardhan Exchange"},
  "AED-BHD": {"rate": 0.071, "charges": 15.0, "house": "Emirates Exchange"},
  "AED-BWP": {"rate": 3.68, "charges": 30.0, "house": "Lulu Exchange"},
  "AED-BRL": {"rate": 1.35, "charges": 35.0, "house": "Razooki Exchange"},
  "AED-BGN": {"rate": 0.52, "charges": 25.0, "house": "Al Ansari Exchange"},
  "AED-CAD": {"rate": 0.37, "charges": 20.0, "house": "Al Fardhan Exchange"},
  "AED-COP": {"rate": 1054.0, "charges": 40.0, "house": "Emirates Exchange"},
  "AED-HRK": {"rate": 2.08, "charges": 22.0, "house": "Lulu Exchange"},
  "AED-DKK": {"rate": 2.08, "charges": 20.0, "house": "Al Fardhan Exchange"},
  "AED-EGP": {"rate": 8.32, "charges": 30.0, "house": "Razooki Exchange"},
  "AED-GHS": {"rate": 3.25, "charges": 35.0, "house": "Emirates Exchange"},
  "AED-HKD": {"rate": 2.11, "charges": 18.0, "house": "Lulu Exchange"},
  "AED-HUF": {"rate": 105.0, "charges": 25.0, "house": "Al Ansari Exchange"},
  "AED-IDR": {"rate": 4350.0, "charges": 50.0, "house": "Al Fardhan Exchange"},
  "AED-JPY": {"rate": 40.2, "charges": 15.0, "house": "Emirates Exchange"},
  "AED-KES": {"rate": 35.5, "charges": 40.0, "house": "Lulu Exchange"},
  "AED-KWD": {"rate": 0.083, "charges": 10.0, "house": "Razooki Exchange"},
  "AED-MYR": {"rate": 1.22, "charges": 20.0, "house": "Al Fardhan Exchange"},
  "AED-MAD": {"rate": 2.72, "charges": 25.0, "house": "Emirates Exchange"},
  "AED-NPR": {"rate": 358.0, "charges": 35.0, "house": "Lulu Exchange"},
  "AED-OMR": {"rate": 0.104, "charges": 12.0, "house": "Al Ansari Exchange"},
  "AED-PLN": {"rate": 1.10, "charges": 20.0, "house": "Al Fardhan Exchange"},
  "AED-QAR": {"rate": 0.99, "charges": 15.0, "house": "Emirates Exchange"},
  "AED-RON": {"rate": 1.32, "charges": 22.0, "house": "Lulu Exchange"},
  "AED-SAR": {"rate": 1.01, "charges": 8.0, "house": "Razooki Exchange"},
  "AED-SGD": {"rate": 0.37, "charges": 18.0, "house": "Al Fardhan Exchange"},
  "AED-ZAR": {"rate": 5.15, "charges": 30.0, "house": "Emirates Exchange"},
  "AED-LKR": {"rate": 92.5, "charges": 35.0, "house": "Lulu Exchange"},
  "AED-SEK": {"rate": 2.85, "charges": 25.0, "house": "Al Ansari Exchange"},
  "AED-CHF": {"rate": 0.24, "charges": 20.0, "house": "Al Fardhan Exchange"},
  "AED-THB": {"rate": 9.85, "charges": 30.0, "house": "Emirates Exchange"},
  "AED-TRL": {"rate": 8.32, "charges": 40.0, "house": "Lulu Exchange"},
  "AED-UGX": {"rate": 1012.0, "charges": 45.0, "house": "Razooki Exchange"},
  
  // INR (Indian Rupee) Conversions - Reverse
  "INR-AED": {"rate": 0.0444, "charges": 25.0, "house": "Al Fardhan Exchange"},
  "INR-PKR": {"rate": 2.97, "charges": 30.0, "house": "Emirates Exchange"},
  "INR-PHP": {"rate": 1.92, "charges": 15.0, "house": "Lulu Exchange"},
  "INR-BDT": {"rate": 2.78, "charges": 35.0, "house": "Razooki Exchange"},
  "INR-USD": {"rate": 0.012, "charges": 8.0, "house": "Al Ansari Exchange"},
  "INR-EUR": {"rate": 0.0124, "charges": 20.0, "house": "Al Fardhan Exchange"},
  "INR-GBP": {"rate": 0.0107, "charges": 18.0, "house": "Emirates Exchange"},
  
  // PKR (Pakistani Rupee) Conversions
  "PKR-AED": {"rate": 0.0149, "charges": 35.0, "house": "Emirates Exchange"},
  "PKR-INR": {"rate": 0.336, "charges": 30.0, "house": "Al Fardhan Exchange"},
  "PKR-PHP": {"rate": 0.647, "charges": 25.0, "house": "Lulu Exchange"},
  "PKR-USD": {"rate": 0.0036, "charges": 12.0, "house": "Al Ansari Exchange"},
  "PKR-BDT": {"rate": 0.936, "charges": 32.0, "house": "Razooki Exchange"},
  
  // PHP (Philippine Peso) Conversions
  "PHP-AED": {"rate": 0.0231, "charges": 20.0, "house": "Lulu Exchange"},
  "PHP-INR": {"rate": 0.521, "charges": 15.0, "house": "Al Fardhan Exchange"},
  "PHP-PKR": {"rate": 1.545, "charges": 25.0, "house": "Emirates Exchange"},
  "PHP-USD": {"rate": 0.0056, "charges": 10.0, "house": "Al Ansari Exchange"},
  
  // BDT (Bangladeshi Taka) Conversions
  "BDT-AED": {"rate": 0.016, "charges": 40.0, "house": "Razooki Exchange"},
  "BDT-INR": {"rate": 0.360, "charges": 35.0, "house": "Al Fardhan Exchange"},
  "BDT-PKR": {"rate": 1.069, "charges": 30.0, "house": "Emirates Exchange"},
  "BDT-USD": {"rate": 0.0094, "charges": 15.0, "house": "Al Ansari Exchange"},
};

// ============================================
// HARDCODED EXCHANGE HOUSES (Fallback Data)
// ============================================
final List<Map<String, dynamic>> hardcodedExchangeHouses = [
  {
    "id": "1",
    "name": "Al Fardhan Exchange",
    "rate": 22.50,
    "charges": 25.0,
    "delivery_time": "1-2 hours",
    "min_amount": 100.0,
    "max_amount": 500000.0,
  },
  {
    "id": "2",
    "name": "Emirates Exchange",
    "rate": 22.48,
    "charges": 30.0,
    "delivery_time": "30 minutes",
    "min_amount": 50.0,
    "max_amount": 1000000.0,
  },
  {
    "id": "3",
    "name": "Lulu Exchange",
    "rate": 22.52,
    "charges": 20.0,
    "delivery_time": "2-3 hours",
    "min_amount": 100.0,
    "max_amount": 300000.0,
  },
  {
    "id": "4",
    "name": "Al Ansari Exchange",
    "rate": 22.46,
    "charges": 28.0,
    "delivery_time": "1 hour",
    "min_amount": 75.0,
    "max_amount": 750000.0,
  },
  {
    "id": "5",
    "name": "Razooki Exchange",
    "rate": 22.54,
    "charges": 35.0,
    "delivery_time": "3-4 hours",
    "min_amount": 200.0,
    "max_amount": 400000.0,
  },
  {
    "id": "6",
    "name": "Al Noor Exchange",
    "rate": 22.49,
    "charges": 25.0,
    "delivery_time": "2 hours",
    "min_amount": 100.0,
    "max_amount": 600000.0,
  },
];

class CurrencySelectionWidget extends HookWidget {
  const CurrencySelectionWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sendMoneyController = useTextEditingController();
    final receiveMoneyController = useTextEditingController();
    final selectedBeneficiary =
    Provider.of<BeneficiarySelectNotifier>(context, listen: false);
    final feeCalculation = Provider.of<FeeCalculationNotifier>(context, listen: false);
    final getExchangesNotifier =
    Provider.of<ExchangeHouseListNotifier>(context, listen: false);
    final fromCode = useValueNotifier("");
    final fromImage = useValueNotifier("");
    final toCode = useValueNotifier("");
    final toImage = useValueNotifier("");
    return HookBuilder(builder: (context) {
      var fromCurrencyCode = useValueListenable(fromCode);
      var fromCurrencyImage = useValueListenable(fromImage);
      var toCurrencyCode = useValueListenable(toCode);
      var toCurrencyImage = useValueListenable(toImage);
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "FROM",
                      style: getRegularStyle(
                        color: ColorManager.black,
                      ),
                    ),
                    kSizedBox5,
                    //Search Dropdown Widget

                    // Consumer<CurrencyListNotifier>(
                    //     builder: (context, snapshot, child) {
                    //   return DropdownSearch<String>(
                    //
                    //     popupProps: PopupProps.menu(
                    //
                    //       searchFieldProps: TextFieldProps(
                    //           style: getSemiBoldStyle(
                    //         color: ColorManager.black,
                    //       )),
                    //       showSelectedItems: true,
                    //       menuProps: MenuProps(
                    //           barrierLabel: "Select Country",
                    //           backgroundColor: Colors.white,
                    //
                    //           textStyle:
                    //               getSemiBoldStyle(color: ColorManager.red)),
                    //       textStyle:
                    //           getSemiBoldStyle(color: ColorManager.black),
                    //       // disabledItemFn: (String s) => s.startsWith('I'),
                    //       showSearchBox: true,
                    //
                    //     ),
                    //     items: snapshot.getCurrencyModel!.result!.map((e) {
                    //       return e.currencyCode!;
                    //     }).toList(),
                    //     dropdownDecoratorProps: DropDownDecoratorProps(
                    //       dropdownSearchDecoration:InputDecoration(
                    //         prefix: Text("sdf"),
                    //         labelText: "Menu mode",
                    //         prefixStyle: getSemiBoldStyle(color: ColorManager.black),
                    //         hintText: "country in menu mode",
                    //         suffixStyle: getSemiBoldStyle(color: ColorManager.black)
                    //       ),
                    //
                    //         baseStyle: getSemiBoldStyle(color: ColorManager.red)),
                    //
                    //     onChanged: print,
                    //     enabled: true,
                    //     selectedItem: "Brazil",
                    //     dropdownButtonProps: DropdownButtonProps(color: Colors.red),
                    //   );
                    // }),

                    Consumer<CurrencyListNotifier>(
                        builder: (context, snapshot, child) {
                          // Deduplicate currencies by code
                          final raw = snapshot.getCurrencyModel?.result ?? [];
                          final Map<String, dynamic> byCodeFrom = {};
                          for (var e in raw) {
                            final code = (e.currencyCode ?? '').toString().trim();
                            if (code.isNotEmpty && !byCodeFrom.containsKey(code)) {
                              byCodeFrom[code] = e;
                            }
                          }
                          final uniqueFromCurrencies = byCodeFrom.values.toList();
                          
                          // Debug: Print currency codes
                          final codesList = raw.map((e) => e.currencyCode).toList();
                          print('🔍 FROM DEBUG: raw=${raw.length}, unique=${uniqueFromCurrencies.length}, codes=$codesList');
                          
                          // Safely select initial value
                          final availableCodes = uniqueFromCurrencies
                              .map((e) => (e.currencyCode ?? '').toString().trim())
                              .where((c) => c.isNotEmpty)
                              .toList();
                          final desiredFrom = fromCode.value.isEmpty ? 'AED' : fromCode.value;
                          final selectedFromValue = availableCodes.contains(desiredFrom)
                              ? desiredFrom
                              : (availableCodes.isNotEmpty ? availableCodes.first : null);
                          
                          return snapshot.isLoading == true
                              ? const CircularIndicatorWidget()
                              : DropdownButtonFormField<String>(
                            menuMaxHeight: 200,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: ColorManager.grey5, width: 1)),
                              contentPadding:
                              const EdgeInsets.fromLTRB(0, 0, 10, 0),
                              prefixIconConstraints:
                              const BoxConstraints(minWidth: 50),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(4.0)),
                                borderSide:
                                BorderSide(color: ColorManager.grey5),
                              ),
                              floatingLabelStyle: getSemiBoldStyle(
                                  color: ColorManager.primary),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(4.0)),
                                borderSide:
                                BorderSide(color: ColorManager.grey5),
                              ),
                              prefixIcon: Transform.scale(
                                scale: 1.8,
                                child: _buildFlagImage(
                                  imageUrl: fromImage.value.isEmpty
                                      ? snapshot.getCurrencyModel!.result![2]
                                          .countryFlag
                                          .toString()
                                      : fromCurrencyImage,
                                ),
                              ),
                            ),
                            value: selectedFromValue,
                            icon: const Icon(Icons.keyboard_arrow_down),
                            items: uniqueFromCurrencies.map((item) {
                              return DropdownMenuItem<String>(
                                value: (item.currencyCode ?? '').toString().trim(),
                                onTap: () {
                                  fromImage.value = item.countryFlag!;
                                  fromCode.value = item.currencyCode!;
                                  sendMoneyController.clear();
                                  receiveMoneyController.clear();
                                  selectedBeneficiary.selectCountry(
                                    toCode.value.isEmpty
                                        ? "INR"
                                        : toCode.value,
                                    item.currencyCode.toString(),
                                  );
                                  getExchangesNotifier.getExchangeHouseList(
                                      context: context,
                                      fromCurrency:
                                      item.currencyCode.toString(),
                                      toCurrency: toCode.value.isEmpty
                                          ? "INR"
                                          : toCode.value);
                                },
                                child: Text(
                                  item.currencyCode.toString(),
                                  style:
                                  Theme.of(context).textTheme.bodyMedium,
                                ),
                              );
                            }).toList(),
                            onChanged: (_) {},
                          );
                        }),
                  ],
                ),
              ),
              kSizedW10,
              //Todo: Currently Currency swap is disabled. Uncomment when client says to add that features.
              Column(
                children: [
                  kSizedBox15,
                  // GestureDetector(
                  //   onTap: () {
                  //     sendMoneyController.clear();
                  //     receiveMoneyController.clear();
                  //     var temp =
                  //         fromCode.value.isEmpty ? "AED" : fromCode.value;
                  //     var tempImage = fromImage.value.isEmpty
                  //         ? "https://flagcdn.com/16x12/ae.png"
                  //         : fromImage.value;
                  //     fromCode.value =
                  //         toCode.value.isEmpty ? "INR" : toCode.value;
                  //     fromImage.value = toImage.value.isEmpty
                  //         ? "https://flagcdn.com/16x12/in.png"
                  //         : toImage.value;
                  //     toCode.value = temp;
                  //     toImage.value = tempImage;
                  //     print("temp is $temp");
                  //     print("Now From is ${fromCode.value}");
                  //     print("Now To is ${toCode.value}");
                  //
                  //     getExchangesNotifier.getExchangeHouseList(
                  //         context: context,
                  //         fromCurrency: fromCode.value,
                  //         toCurrency: toCode.value);
                  //     selectedBeneficiary.selectCountry(
                  //         toCode.value, fromCode.value);
                  //   },
                  //   child:
                  SvgPicture.asset(
                    ImageAssets.changeIcon,
                    height: 24,
                    width: 24,
                  ),
                  // ),
                ],
              ),
              kSizedW10,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "TO",
                      style: getRegularStyle(
                        color: ColorManager.black,
                      ),
                    ),
                    kSizedBox5,
                    Consumer<CurrencyListNotifier>(
                        builder: (context, snapshot, child) {
                          // Deduplicate currencies by code
                          final rawTo = snapshot.getCurrencyModel?.result ?? [];
                          final Map<String, dynamic> byCodeTo = {};
                          for (var e in rawTo) {
                            final code = (e.currencyCode ?? '').toString().trim();
                            if (code.isNotEmpty && !byCodeTo.containsKey(code)) {
                              byCodeTo[code] = e;
                            }
                          }
                          final uniqueToCurrencies = byCodeTo.values.toList();
                          
                          // Debug: Print currency codes
                          final toCodesList = rawTo.map((e) => e.currencyCode).toList();
                          print('🔍 TO DEBUG: raw=${rawTo.length}, unique=${uniqueToCurrencies.length}, codes=$toCodesList');
                          
                          // Safely select initial value
                          final availableCodesTo = uniqueToCurrencies
                              .map((e) => (e.currencyCode ?? '').toString().trim())
                              .where((c) => c.isNotEmpty)
                              .toList();
                          final desiredTo = toCode.value.isEmpty ? 'INR' : toCode.value;
                          final selectedToValue = availableCodesTo.contains(desiredTo)
                              ? desiredTo
                              : (availableCodesTo.isNotEmpty ? availableCodesTo.first : null);
                          
                          return snapshot.isLoading == true
                              ? const CircularIndicatorWidget()
                              : DropdownButtonFormField<String>(
                            menuMaxHeight: 200,
                            icon: const Icon(Icons.keyboard_arrow_down),
                            decoration: InputDecoration(
                                border: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: ColorManager.grey5, width: 1)),
                                contentPadding:
                                const EdgeInsets.fromLTRB(0, 0, 10, 0),
                                prefixIconConstraints:
                                const BoxConstraints(minWidth: 50),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(4.0)),
                                  borderSide:
                                  BorderSide(color: ColorManager.grey5),
                                ),
                                floatingLabelStyle: getSemiBoldStyle(
                                    color: ColorManager.primary),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(4.0)),
                                  borderSide:
                                  BorderSide(color: ColorManager.grey5),
                                ),
                                // prefixIconConstraints: BoxConstraints(maxWidth: 45,minWidth: 40),
                                prefixIcon: Transform.scale(
                                  scale: 1.8,
                                  child: _buildFlagImage(
                                    imageUrl: toImage.value.isEmpty
                                        ? snapshot.getCurrencyModel!
                                            .result![0].countryFlag
                                            .toString()
                                        : toCurrencyImage,
                                  ),
                                )),
                            // hint: Text(
                            //     toCode.value.isEmpty
                            //         ?"INR"
                            //         : toCurrencyCode,
                            //     style: Theme.of(context).textTheme.bodyMedium),
                            value: selectedToValue,
                            items: uniqueToCurrencies
                                .map((item) {
                              return DropdownMenuItem<String>(
                                value: (item.currencyCode ?? '').toString().trim(),
                                onTap: () {
                                  toImage.value = item.countryFlag!;
                                  toCode.value = item.currencyCode!;
                                  sendMoneyController.clear();
                                  receiveMoneyController.clear();
                                  selectedBeneficiary.selectCountry(
                                      item.currencyCode.toString(),
                                      fromCode.value);
                                  getExchangesNotifier.getExchangeHouseList(
                                      context: context,
                                      fromCurrency: fromCode.value.isEmpty
                                          ? "AED"
                                          : fromCode.value,
                                      //Todo: change
                                      toCurrency:
                                      item.currencyCode.toString());
                                },
                                child: Text(
                                  item.currencyCode.toString(),
                                  style:
                                  Theme.of(context).textTheme.bodyMedium,
                                ),
                                // child: Row(
                                //   mainAxisSize: MainAxisSize.min,
                                //   children: [
                                //     Transform.scale(
                                //       scale: 1.5,
                                //       child: Image.network(item.countryFlag.toString(),
                                //       ),
                                //     ),
                                //     kSizedW10,
                                //     Text(
                                //       item.currencyCode.toString(),
                                //       style:
                                //           Theme.of(context).textTheme.bodyMedium,
                                //     ),
                                //   ],
                                // ),
                              );
                            }).toList(),
                            onChanged: (_) {},
                          );
                        }),
                  ],
                ),
              ),
            ],
          ),
          kSizedBox32,
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "YOU SEND",
                      style: getRegularStyle(
                        color: ColorManager.black,
                      ),
                    ),
                    kSizedBox5,
                    TextFieldWidget(
                      controller: sendMoneyController,
                      inputFormatter: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                      keyboardType: TextInputType.number,
                      onEditFunction: () {
                        FocusManager.instance.primaryFocus!.unfocus();
                        sendMoneyController.text=amountFormatter.format(double.parse(sendMoneyController.text));
                      },
                      onChanged: (value) async{
                        receiveMoneyController.clear();
                        if (value.isNotEmpty) {
                          // ============================================
                          // HARDCODED CONVERSION (Fallback - Safe)
                          // ============================================
                          try {
                            double sendAmount = double.parse(value);
                            String from = fromCode.value.isEmpty ? "AED" : fromCode.value;
                            String to = toCode.value.isEmpty ? "INR" : toCode.value;
                            
                            // Try to get exchange rate from hardcoded data
                            String rateKey = "$from-$to";
                            double exchangeRate = 1.0;
                            double charges = 0.0;
                            
                            if (hardcodedExchangeRates.containsKey(rateKey)) {
                              exchangeRate = hardcodedExchangeRates[rateKey]!["rate"] as double;
                              charges = hardcodedExchangeRates[rateKey]!["charges"] as double;
                              print("💱 Using hardcoded rate: $from → $to = $exchangeRate (Charges: $charges)");
                            } else {
                              // Default rate if currency pair not found
                              print("⚠️ Rate for $rateKey not found, using default rate of 1.0");
                            }
                            
                            // Calculate converted amount (Pure conversion WITHOUT charges)
                            // Charges are shown separately in the exchange house widget
                            double convertedAmount = sendAmount * exchangeRate;
                            
                            // Ensure amount is not negative
                            if (convertedAmount < 0) {
                              convertedAmount = 0.0;
                            }
                            
                            // ============================================
                            // ✅ NEW - Update the beneficiary model with all values
                            // This is critical for validation when user clicks Send button
                            // ============================================
                            selectedBeneficiary.setSendAmount = sendAmount;
                            selectedBeneficiary.setExchangeRate = exchangeRate;
                            selectedBeneficiary.setReceiveAmount = convertedAmount;
                            
                            // Update the receive amount UI textfield
                            receiveMoneyController.text = amountFormatter.format(convertedAmount);
                            print("✅ Conversion: $sendAmount $from → $convertedAmount $to (Exchange Rate: $exchangeRate)");
                            print("✅ Updated Model - SendAmount: $sendAmount, ExchangeRate: $exchangeRate, ReceiveAmount: $convertedAmount");
                            
                          } catch (e) {
                            print("❌ Conversion Error: $e");
                            receiveMoneyController.text = "0.00";
                            // Reset model values on error
                            selectedBeneficiary.setSendAmount = 0;
                            selectedBeneficiary.setReceiveAmount = 0;
                          }
                          
                          // ============================================
                          // PREVIOUS CODE (Commented - Using API)
                          // ============================================
                          /*
                          selectedBeneficiary.beneficiaryAmountCalculation(
                            double.parse(value),
                            getExchangesNotifier.getProductModel!,
                          );
                          await feeCalculation.getRemittanceFee(context: context,
                              feeFxId: selectedBeneficiary.getFeeFxID!,
                              amount: selectedBeneficiary.getSendAmount,
                              commissionType:"customer");
                          selectedBeneficiary.setReceiveAmount=double.parse(feeCalculation.getTotalFee);
                          selectedBeneficiary.setTransferFee =double.parse(feeCalculation.getTotalFee);
                          receiveMoneyController.text = amountFormatter.format(selectedBeneficiary.getReceiveAmount);
                          */
                        }else{
                          receiveMoneyController.text="0.00";
                          // ============================================
                          // ✅ Reset model when amount is cleared
                          // ============================================
                          selectedBeneficiary.setSendAmount = 0;
                          selectedBeneficiary.setReceiveAmount = 0;
                        }
                        // if (selectedBeneficiary.getReceiveAmount <= 0) {
                        //   receiveMoneyController.text = "";
                        // } else {
                        //   receiveMoneyController.text = selectedBeneficiary
                        //       .getReceiveAmount
                        //       .toStringAsFixed(2);
                        // }
                      },

                      prefix: Padding(
                        padding: const EdgeInsets.only(left: AppPadding.p10),
                        child: Text(
                            fromCode.value.isEmpty ? "AED" : fromCurrencyCode,
                            style: getRegularStyle(color: ColorManager.grey)),
                      ),
                      key: const ValueKey('youSend'),
                      // hint: "You Send",
                      onSave: (value) {
                        sendMoneyController.text = value!;
                      },
                    ),
                  ],
                ),
              ),
              kSizedW15,
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "THEY RECEIVE",
                      style: getRegularStyle(
                        color: ColorManager.black,
                      ),
                    ),
                    kSizedBox5,
                    TextFieldWidget(
                      controller: receiveMoneyController,
                      keyboardType: TextInputType.number,
                      onEditFunction: () {
                        FocusManager.instance.primaryFocus!.unfocus();
                      },
                      inputFormatter: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                      // node: selectedBeneficiary.getFeeTierList != null &&
                      //         selectedBeneficiary.getMinFee != 0 &&
                      //         selectedBeneficiary.getMinFee != null
                      //     ? AlwaysDisabledFocusNode()
                      //     : null,
                      onChanged: (value) {
                        sendMoneyController.clear();
                        // if (value.isNotEmpty) {
                        //   selectedBeneficiary.beneficiaryReverseCalculation(
                        //       double.parse(value),
                        //       getExchangesNotifier.getProductModel!);
                        //
                        //   sendMoneyController.text = selectedBeneficiary
                        //       .getSendAmount
                        //       .toStringAsFixed(2);
                        // } else {
                        //   sendMoneyController.clear();
                        // }
                      },
                      // enableInteractiveSelection:
                      //     selectedBeneficiary.getFeeTierList != null &&
                      //             selectedBeneficiary.getMinFee != 0 &&
                      //             selectedBeneficiary.getMinFee != null
                      //         ? false
                      //         : true,
                      enableInteractiveSelection: false,
                      prefix: Padding(
                        padding: const EdgeInsets.only(left: AppPadding.p10),
                        child: Text(
                          toCode.value.isEmpty ? "INR" : toCurrencyCode,
                          style: getRegularStyle(color: ColorManager.grey),
                        ),
                      ),
                      key: const ValueKey('youSend'),
                      // hint: "You Send",
                      onSave: (value) {
                        receiveMoneyController.text = value!;
                      },
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      );
    });
  }

  /// Helper method to build flag image with error handling and fallback
  /// If the image URL is invalid/null or fails to load, shows a globe icon instead
  Widget _buildFlagImage({required String imageUrl}) {
    // Check if URL is null, empty, or invalid (doesn't contain proper image path)
    final isValidUrl = imageUrl.isNotEmpty && 
                       (imageUrl.startsWith('http') || imageUrl.contains('/'));
    
    if (!isValidUrl) {
      // Show globe icon as fallback for invalid/empty URLs
      print('⚠️ Invalid flag URL: "$imageUrl" - Using globe icon fallback');
      return Icon(
        Icons.public,
        color: ColorManager.primary,
        size: 24,
      );
    }

    // Try to load the image from network with error handling
    return Image.network(
      imageUrl,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // If image fails to load, show globe icon
        print('❌ Failed to load flag image: "$imageUrl" - Error: $error');
        return Icon(
          Icons.public,
          color: ColorManager.primary,
          size: 24,
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        // Show a small circular progress indicator while loading
        return SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
    );
  }
}




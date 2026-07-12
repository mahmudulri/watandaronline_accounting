import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/hawala_currency_controller.dart';
import '../global controller/languages_controller.dart';

class HawalaCurrencyScreen extends StatefulWidget {
  const HawalaCurrencyScreen({super.key});

  @override
  State<HawalaCurrencyScreen> createState() => _HawalaCurrencyScreenState();
}

class _HawalaCurrencyScreenState extends State<HawalaCurrencyScreen> {
  final box = GetStorage();

  final HawalaCurrencyController hawalacurrencycontroller = Get.put(
    HawalaCurrencyController(),
  );

  final LanguagesController languagesController = Get.put(
    LanguagesController(),
  );

  static const Color bgColor = Color(0xff010E2A);
  static const Color tableBgOne = Color(0xff062A63);
  static const Color tableBgTwo = Color(0xff02153A);
  static const Color goldColor = Color(0xffF0B953);
  static const Color greenColor = Color(0xff36F2B2);
  static const Color blueTextColor = Color(0xff58A6FF);
  static const Color borderBlue = Color(0xff1476FF);

  @override
  void initState() {
    super.initState();
    hawalacurrencycontroller.fetchcurrency();
  }

  String getLocalizedCurrencyName({
    required String? code,
    required String? fallbackName,
  }) {
    final currencyCode = code?.trim().toUpperCase() ?? "";
    final defaultName = fallbackName?.trim() ?? "";

    if (currencyCode.isEmpty) {
      return defaultName.isEmpty ? "-" : defaultName;
    }

    final translationKey = "CURRENCY_$currencyCode";
    final translatedName = languagesController.tr(translationKey).trim();

    if (translatedName.isEmpty || translatedName == translationKey) {
      return defaultName.isEmpty ? currencyCode : defaultName;
    }

    return translatedName;
  }

  String getCurrencyFlag({required String? code, required String? symbol}) {
    final currencyCode = code?.trim().toUpperCase() ?? "";
    final currencySymbol = symbol?.trim().toUpperCase() ?? "";

    switch (currencyCode) {
      case "AFN":
        return "assets/flags/afghanistan.png";

      case "IRR":
      case "TMN":
        return "assets/flags/iran.png";

      case "TRY":
      case "LIR":
      case "TL":
        return "assets/flags/turkey.png";

      case "USD":
        return "assets/flags/usa.png";

      case "BDT":
        return "assets/flags/bangladesh.png";
    }

    switch (currencySymbol) {
      case "AFN":
        return "assets/flags/afghanistan.png";

      case "IRR":
      case "TMN":
        return "assets/flags/iran.png";

      case "TRY":
      case "LIR":
      case "TL":
      case "₺":
        return "assets/flags/turkey.png";

      case "USD":
      case "\$":
        return "assets/flags/usa.png";

      case "BDT":
      case "৳":
      case "TK":
        return "assets/flags/bangladesh.png";

      default:
        return "assets/flags/default.png";
    }
  }

  String getDisplayCode({required String? code, required String? symbol}) {
    final currencyCode = code?.trim() ?? "";
    final currencySymbol = symbol?.trim() ?? "";

    if (currencyCode.isNotEmpty) {
      return currencyCode.toUpperCase();
    }

    if (currencySymbol.isNotEmpty) {
      return currencySymbol.toUpperCase();
    }

    return "-";
  }

  String getAmountInLetter({
    required String? amount,
    required String? apiAmountInLetter,
  }) {
    final apiText = apiAmountInLetter?.trim() ?? "";

    if (apiText.isNotEmpty) {
      return apiText;
    }

    final amountText = amount?.trim() ?? "";

    if (amountText.isEmpty) {
      return "-";
    }

    final parsedAmount = double.tryParse(amountText);

    if (parsedAmount == null) {
      return "-";
    }

    final wholeNumber = parsedAmount.truncate();
    final decimalText = amountText.contains(".")
        ? amountText.split(".").last
        : "";

    String result = numberToEnglishWords(wholeNumber);

    final cleanedDecimal = decimalText.replaceFirst(RegExp(r'0+$'), "");

    if (cleanedDecimal.isNotEmpty) {
      final decimalWords = cleanedDecimal
          .split("")
          .map((digit) {
            final value = int.tryParse(digit);

            if (value == null) {
              return "";
            }

            return numberToEnglishWords(value);
          })
          .where((word) => word.isNotEmpty)
          .join(" ");

      if (decimalWords.isNotEmpty) {
        result = "$result Point $decimalWords";
      }
    }

    return result.trim().isEmpty ? "-" : result.trim();
  }

  String numberToEnglishWords(int number) {
    if (number == 0) {
      return "Zero";
    }

    if (number < 0) {
      return "Minus ${numberToEnglishWords(number.abs())}";
    }

    const belowTwenty = [
      "",
      "One",
      "Two",
      "Three",
      "Four",
      "Five",
      "Six",
      "Seven",
      "Eight",
      "Nine",
      "Ten",
      "Eleven",
      "Twelve",
      "Thirteen",
      "Fourteen",
      "Fifteen",
      "Sixteen",
      "Seventeen",
      "Eighteen",
      "Nineteen",
    ];

    const tens = [
      "",
      "",
      "Twenty",
      "Thirty",
      "Forty",
      "Fifty",
      "Sixty",
      "Seventy",
      "Eighty",
      "Ninety",
    ];

    String convertBelowThousand(int value) {
      final words = <String>[];
      var remainingValue = value;

      if (remainingValue >= 100) {
        words.add("${belowTwenty[remainingValue ~/ 100]} Hundred");

        remainingValue %= 100;
      }

      if (remainingValue >= 20) {
        words.add(tens[remainingValue ~/ 10]);

        if (remainingValue % 10 != 0) {
          words.add(belowTwenty[remainingValue % 10]);
        }
      } else if (remainingValue > 0) {
        words.add(belowTwenty[remainingValue]);
      }

      return words.join(" ");
    }

    final words = <String>[];
    var remainingNumber = number;

    if (remainingNumber >= 1000000000000) {
      words.add(
        "${numberToEnglishWords(remainingNumber ~/ 1000000000000)} Trillion",
      );

      remainingNumber %= 1000000000000;
    }

    if (remainingNumber >= 1000000000) {
      words.add(
        "${numberToEnglishWords(remainingNumber ~/ 1000000000)} Billion",
      );

      remainingNumber %= 1000000000;
    }

    if (remainingNumber >= 1000000) {
      words.add("${numberToEnglishWords(remainingNumber ~/ 1000000)} Million");

      remainingNumber %= 1000000;
    }

    if (remainingNumber >= 1000) {
      words.add("${numberToEnglishWords(remainingNumber ~/ 1000)} Thousand");

      remainingNumber %= 1000;
    }

    if (remainingNumber > 0) {
      words.add(convertBelowThousand(remainingNumber));
    }

    return words.join(" ").trim();
  }

  String getRateDescription({
    required String? apiDescription,
    required String amountInLetter,
    required String fromName,
    required String toName,
    required String buyingRate,
    required String sellingRate,
    required String toCurrencyCode,
  }) {
    final description = apiDescription?.trim() ?? "";

    if (description.isNotEmpty) {
      return description;
    }

    return "$amountInLetter $fromName to $toName. "
        "Buying $buyingRate $toCurrencyCode, "
        "Selling $sellingRate $toCurrencyCode.";
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: goldColor,
              size: 20,
            ),
          ),
          title: Text(
            languagesController.tr("HAWALA_RATES"),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: .3,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    hawalacurrencycontroller.fetchcurrency();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: const Color(0xff032A67).withOpacity(.35),
                      border: Border.all(
                        color: const Color(0xff1476FF).withOpacity(.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          size: 16,
                          color: Color(0xff58A6FF),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          languagesController.tr("REFRESH"),
                          style: const TextStyle(
                            color: Color(0xff58A6FF),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Container(
          height: screenHeight,
          width: screenWidth,
          color: bgColor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Obx(() {
              if (hawalacurrencycontroller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: goldColor),
                );
              }

              final rates =
                  hawalacurrencycontroller.allcurrencylist.value.data?.rates ??
                  [];

              if (rates.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.currency_exchange_outlined,
                        size: 60,
                        color: Colors.white.withOpacity(.4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        languagesController.tr("NO_DATA_FOUND"),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  _exchangeRateBanner(),
                  const SizedBox(height: 10),
                  headerbox(
                    screenWidth: screenWidth,
                    languagesController: languagesController,
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 5);
                      },
                      physics: const BouncingScrollPhysics(),
                      itemCount: rates.length,
                      itemBuilder: (context, index) {
                        final data = rates[index];

                        final amount = data.amount?.toString().trim() ?? "-";

                        final amountInLetter = getAmountInLetter(
                          amount: data.amount?.toString(),
                          apiAmountInLetter: data.amountInLetter?.toString(),
                        );

                        final fromName = getLocalizedCurrencyName(
                          code: data.fromCurrency?.code?.toString(),
                          fallbackName: data.fromCurrency?.name?.toString(),
                        );

                        final toName = getLocalizedCurrencyName(
                          code: data.toCurrency?.code?.toString(),
                          fallbackName: data.toCurrency?.name?.toString(),
                        );

                        final fromCode = getDisplayCode(
                          code: data.fromCurrency?.code?.toString(),
                          symbol: data.fromCurrency?.symbol?.toString(),
                        );

                        final toCode = getDisplayCode(
                          code: data.toCurrency?.code?.toString(),
                          symbol: data.toCurrency?.symbol?.toString(),
                        );

                        final fromFlag = getCurrencyFlag(
                          code: data.fromCurrency?.code?.toString(),
                          symbol: data.fromCurrency?.symbol?.toString(),
                        );

                        final toFlag = getCurrencyFlag(
                          code: data.toCurrency?.code?.toString(),
                          symbol: data.toCurrency?.symbol?.toString(),
                        );

                        final buyingRate =
                            data.buyRate?.toString().trim() ?? "-";

                        final sellingRate =
                            data.sellRate?.toString().trim() ?? "-";

                        final description = getRateDescription(
                          apiDescription: data.description?.toString(),
                          amountInLetter: amountInLetter,
                          fromName: fromName,
                          toName: toName,
                          buyingRate: buyingRate,
                          sellingRate: sellingRate,
                          toCurrencyCode: toCode,
                        );

                        return Container(
                          height: 120,
                          width: screenWidth,
                          decoration: BoxDecoration(
                            color: const Color(0xff02153A),
                            border: Border.all(color: const Color(0xff032A67)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Container(
                                  margin: const EdgeInsets.only(
                                    left: 8,
                                    right: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      // Amount
                                      Expanded(
                                        flex: 2,
                                        child: Container(
                                          height: double.infinity,
                                          alignment: Alignment.center,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                amount,
                                                style: const TextStyle(
                                                  color: Colors.amber,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                amountInLetter,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 8,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      Container(
                                        width: 1,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        color: Colors.white.withOpacity(.12),
                                      ),

                                      // From Currency
                                      Expanded(
                                        flex: 3,
                                        child: Container(
                                          height: double.infinity,
                                          alignment: Alignment.center,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                child: Image.asset(
                                                  fromFlag,
                                                  height: 25,
                                                  width: 30,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return Image.asset(
                                                          "assets/flags/default.png",
                                                          height: 25,
                                                          width: 30,
                                                          fit: BoxFit.cover,
                                                        );
                                                      },
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              Flexible(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      fromName,
                                                      maxLines: 2,
                                                      softWrap: true,
                                                      overflow:
                                                          TextOverflow.visible,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 7,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      fromCode,
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xffAEB9D2,
                                                        ),
                                                        fontSize: 7,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // To Currency
                                      Expanded(
                                        flex: 3,
                                        child: Container(
                                          height: double.infinity,
                                          alignment: Alignment.center,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                child: Image.asset(
                                                  toFlag,
                                                  height: 25,
                                                  width: 30,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return Image.asset(
                                                          "assets/flags/default.png",
                                                          height: 25,
                                                          width: 30,
                                                          fit: BoxFit.cover,
                                                        );
                                                      },
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              Flexible(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      toName,
                                                      maxLines: 2,
                                                      softWrap: true,
                                                      overflow:
                                                          TextOverflow.visible,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 7,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      toCode,
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xffAEB9D2,
                                                        ),
                                                        fontSize: 7,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // Buying
                                      Expanded(
                                        flex: 2,
                                        child: Container(
                                          height: double.infinity,
                                          alignment: Alignment.center,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                buyingRate,
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Color(0xff36F2B2),
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xff36F2B2,
                                                  ).withOpacity(.08),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xff36F2B2,
                                                    ).withOpacity(.55),
                                                  ),
                                                ),
                                                child: Text(
                                                  toCode,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Color(0xff36F2B2),
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // Selling
                                      Expanded(
                                        flex: 2,
                                        child: Container(
                                          height: double.infinity,
                                          alignment: Alignment.center,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                sellingRate,
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Color(0xff6394FF),
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xff6394FF,
                                                  ).withOpacity(.08),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xff6394FF,
                                                    ).withOpacity(.55),
                                                  ),
                                                ),
                                                child: Text(
                                                  toCode,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Color(0xff6394FF),
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              Container(
                                height: 1,
                                width: screenWidth,
                                color: const Color(0xff032A67),
                              ),

                              Expanded(
                                flex: 1,
                                child: Container(
                                  width: double.infinity,
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xffAEB9D2),
                                      fontSize: 9,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _exchangeRateBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff032A67), Color(0xff02153A)],
        ),
        border: Border.all(color: Colors.white.withOpacity(.08)),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff1E63FF), Color(0xff0A3FAE)],
              ),
              border: Border.all(color: Colors.white.withOpacity(.15)),
            ),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xffA7D0FF), Color(0xff4D8EFF)],
                ),
              ),
              child: const Icon(
                Icons.attach_money_rounded,
                color: Color(0xff0A3FAE),
                size: 18,
              ),
            ),
          ),

          const SizedBox(width: 5),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languagesController.tr("EXCHANGE_RATES"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  languagesController.tr(
                    "LIVE_RATES_ARE_UPDATED_EVERY_60_SECONDS",
                  ),
                  style: TextStyle(
                    color: Colors.white.withOpacity(.65),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, color: Color(0xff36F2B2), size: 8),
                    const SizedBox(width: 4),
                    Text(
                      languagesController.tr("LIVE"),
                      style: const TextStyle(
                        color: Color(0xff36F2B2),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  languagesController.tr("UPDATED_NOW"),
                  style: TextStyle(
                    color: Colors.white.withOpacity(.60),
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class headerbox extends StatelessWidget {
  const headerbox({
    super.key,
    required this.screenWidth,
    required this.languagesController,
  });

  final double screenWidth;
  final LanguagesController languagesController;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: screenWidth,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xff02153A),
        border: Border.all(color: Colors.white.withOpacity(.08)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              height: double.infinity,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        color: Color(0xff6394FF),
                        size: 10,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          languagesController.tr("AMOUNT"),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    languagesController.tr("IN_LETTER"),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xffAEB9D2),
                      fontSize: 7,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Container(
            width: 1,
            margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
            color: Colors.white.withOpacity(.12),
          ),

          Expanded(
            flex: 3,
            child: Container(
              height: double.infinity,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    color: Color(0xff6394FF),
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      languagesController.tr("FROM"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Container(
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    color: Color(0xff6394FF),
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      languagesController.tr("TO"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Container(
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    color: Color(0xff36F2B2),
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      languagesController.tr("BUYING"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Container(
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.sell_outlined,
                    color: Color(0xff6394FF),
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      languagesController.tr("SELLING"),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

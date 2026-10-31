import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../controllers/dashboard_controller.dart';
import '../global controller/languages_controller.dart';

class FinancialScreen extends StatelessWidget {
  FinancialScreen({super.key});

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  final DashboardController dashboardController =
      Get.find<DashboardController>();

  final GetStorage box = GetStorage();

  String numberToLocalizedWords({
    required int integerValue,
    required String decimalValue,
    required LanguagesController languagesController,
  }) {
    final String integerWords = _convertIntegerToWords(
      integerValue,
      languagesController,
    );

    final String cleanDecimal = decimalValue.trim();

    if (cleanDecimal.isEmpty) {
      return integerWords;
    }

    final String decimalWords = cleanDecimal
        .split('')
        .where((digit) => RegExp(r'^\d$').hasMatch(digit))
        .map((digit) => languagesController.tr('NUMBER_$digit'))
        .join(' ');

    if (decimalWords.isEmpty) {
      return integerWords;
    }

    return '$integerWords '
        '${languagesController.tr("NUMBER_POINT")} '
        '$decimalWords';
  }

  String _convertIntegerToWords(
    int number,
    LanguagesController languagesController,
  ) {
    if (number == 0) {
      return languagesController.tr('NUMBER_0');
    }

    if (number < 0) {
      return '${languagesController.tr("NUMBER_MINUS")} '
          '${_convertIntegerToWords(number.abs(), languagesController)}';
    }

    final List<String> parts = [];

    if (number >= 1000000000) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 1000000000, languagesController)} ${languagesController.tr("NUMBER_BILLION")}',
      );

      number %= 1000000000;
    }

    if (number >= 1000000) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 1000000, languagesController)} ${languagesController.tr("NUMBER_MILLION")}',
      );

      number %= 1000000;
    }

    if (number >= 1000) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 1000, languagesController)} ${languagesController.tr("NUMBER_THOUSAND")}',
      );

      number %= 1000;
    }

    if (number >= 100) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 100, languagesController)} ${languagesController.tr("NUMBER_HUNDRED")}',
      );

      number %= 100;
    }

    if (number > 0) {
      parts.add(_convertBelowHundred(number, languagesController));
    }

    return parts.join(' ').trim();
  }

  String _convertBelowHundred(
    int number,
    LanguagesController languagesController,
  ) {
    if (number < 20) {
      return languagesController.tr('NUMBER_$number');
    }

    final int tens = (number ~/ 10) * 10;
    final int ones = number % 10;

    if (ones == 0) {
      return languagesController.tr('NUMBER_$tens');
    }

    return '${languagesController.tr("NUMBER_$tens")} '
        '${languagesController.tr("NUMBER_$ones")}';
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate = DateFormat(
      'dd MMM yyyy',
    ).format(DateTime.now());

    final String currencyCode =
        box.read('currency_code')?.toString().toUpperCase() ?? '';

    return Scaffold(
      backgroundColor: const Color(0xff02153A),
      appBar: AppBar(
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xff02153A),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          languagesController.tr('FINANCIAL_REPORT'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          final dashboardData = dashboardController.alldashboardData.value.data;

          if (dashboardController.isLoading.value && dashboardData == null) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xffF0B953)),
            );
          }

          return RefreshIndicator(
            color: const Color(0xffF0B953),
            backgroundColor: const Color(0xff0B2A66),
            onRefresh: () async {
              await dashboardController.fetchDashboardData();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(15, 16, 15, 30),
              child: Column(
                children: [
                  _FinancialHeader(
                    formattedDate: formattedDate,
                    currencyCode: currencyCode,
                    languagesController: languagesController,
                  ),

                  const SizedBox(height: 16),

                  BalanceBox(
                    icon: Icons.account_balance_wallet_rounded,
                    boxname: languagesController.tr('BALANCE'),
                    balance: dashboardData?.balance?.toString(),
                    currencyCode: currencyCode,
                    languagesController: languagesController,
                    numberToLocalizedWords: numberToLocalizedWords,
                  ),

                  const SizedBox(height: 10),

                  BalanceBox(
                    icon: Icons.shopping_cart_checkout_rounded,
                    boxname: languagesController.tr('SALE'),
                    balance: dashboardData?.totalSoldAmount?.toString(),
                    currencyCode: currencyCode,
                    languagesController: languagesController,
                    numberToLocalizedWords: numberToLocalizedWords,
                  ),

                  const SizedBox(height: 10),

                  BalanceBox(
                    icon: Icons.trending_down_rounded,
                    boxname: languagesController.tr('DEBIT'),
                    balance: dashboardData?.totalSoldAmount?.toString(),
                    currencyCode: currencyCode,
                    languagesController: languagesController,
                    numberToLocalizedWords: numberToLocalizedWords,
                  ),

                  const SizedBox(height: 10),

                  BalanceBox(
                    icon: Icons.trending_up_rounded,
                    boxname: languagesController.tr('PROFIT'),
                    balance: dashboardData?.totalRevenue?.toString(),
                    currencyCode: currencyCode,
                    languagesController: languagesController,
                    numberToLocalizedWords: numberToLocalizedWords,
                  ),

                  const SizedBox(height: 10),

                  BalanceBox(
                    icon: Icons.payments_rounded,
                    boxname: languagesController.tr('LOAN_BALANCE'),
                    balance: dashboardData?.loanBalance?.toString(),
                    currencyCode: currencyCode,
                    languagesController: languagesController,
                    numberToLocalizedWords: numberToLocalizedWords,
                  ),

                  const SizedBox(height: 10),

                  BalanceBox(
                    icon: Icons.monetization_on_rounded,
                    boxname: languagesController.tr('COMISSION'),
                    balance: dashboardData?.userInfo?.totalearning?.toString(),
                    currencyCode: currencyCode,
                    languagesController: languagesController,
                    numberToLocalizedWords: numberToLocalizedWords,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _FinancialHeader extends StatelessWidget {
  const _FinancialHeader({
    required this.formattedDate,
    required this.currencyCode,
    required this.languagesController,
  });

  final String formattedDate;
  final String currencyCode;
  final LanguagesController languagesController;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff0B2A66), Color(0xff04163E)],
        ),
        border: Border.all(color: Colors.white.withOpacity(.08), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(.20),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _InfoRow(title: languagesController.tr('DATE'), value: formattedDate),
          const SizedBox(height: 10),
          _InfoRow(
            title: languagesController.tr('CURRENCY'),
            value: currencyCode,
            isBadge: true,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.title,
    required this.value,
    this.isBadge = false,
  });

  final String title;
  final String value;
  final bool isBadge;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(.05),
        border: Border.all(color: Colors.white.withOpacity(.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withOpacity(.72),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(width: 10),

          if (isBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  colors: [Color(0xff1E5EFF), Color(0xff0A2F7A)],
                ),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

typedef LocalizedNumberConverter =
    String Function({
      required int integerValue,
      required String decimalValue,
      required LanguagesController languagesController,
    });

class BalanceBox extends StatelessWidget {
  const BalanceBox({
    super.key,
    required this.icon,
    required this.boxname,
    required this.balance,
    required this.currencyCode,
    required this.languagesController,
    required this.numberToLocalizedWords,
  });

  final IconData icon;
  final String? boxname;
  final String? balance;
  final String currencyCode;
  final LanguagesController languagesController;
  final LocalizedNumberConverter numberToLocalizedWords;

  String get cleanBalance {
    final String value = (balance ?? '0').replaceAll(',', '').trim();

    if (value.isEmpty || value.toLowerCase() == 'null') {
      return '0';
    }

    return value;
  }

  String formatAmount() {
    try {
      final bool isNegative = cleanBalance.startsWith('-');

      final String positiveValue = isNegative
          ? cleanBalance.substring(1)
          : cleanBalance;

      final List<String> parts = positiveValue.split('.');

      final String integerPart = parts.first.trim().isEmpty
          ? '0'
          : parts.first.trim();

      final String decimalPart = parts.length > 1
          ? parts.sublist(1).join('')
          : '';

      final int integerValue = int.tryParse(integerPart) ?? 0;

      final String formattedInteger = NumberFormat(
        '#,##0',
        'en_US',
      ).format(integerValue);

      final String formattedAmount = decimalPart.isNotEmpty
          ? '$formattedInteger.$decimalPart'
          : formattedInteger;

      return isNegative ? '-$formattedAmount' : formattedAmount;
    } catch (e) {
      return cleanBalance;
    }
  }

  String generateBalanceInWords() {
    try {
      final bool isNegative = cleanBalance.startsWith('-');

      final String positiveValue = isNegative
          ? cleanBalance.substring(1)
          : cleanBalance;

      final List<String> parts = positiveValue.split('.');

      final String integerPart = parts.first.trim().isEmpty
          ? '0'
          : parts.first.trim();

      final String decimalPart = parts.length > 1
          ? parts.sublist(1).join('')
          : '';

      final int originalIntegerValue = int.tryParse(integerPart) ?? 0;

      /*
     * Digit amount পরিবর্তন হবে না।
     *
     * শুধু IRR-এর words তৈরির সময় integer অংশ
     * 1000 দিয়ে multiply হবে, Homepage-এর মতো।
     */
      final int wordIntegerValue = currencyCode.toUpperCase() == 'IRR'
          ? originalIntegerValue * 1000
          : originalIntegerValue;

      String result = numberToLocalizedWords(
        integerValue: wordIntegerValue,
        decimalValue: decimalPart,
        languagesController: languagesController,
      ).trim();

      if (isNegative) {
        result = '${languagesController.tr("NUMBER_MINUS")} $result';
      }

      return result;
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String fullBalanceText = generateBalanceInWords();

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 115),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff0B2A66), Color(0xff04163E)],
        ),
        border: Border.all(color: Colors.white.withOpacity(.08), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(.20),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(.09),
                    Colors.white.withOpacity(.03),
                  ],
                ),
                border: Border.all(color: Colors.white.withOpacity(.08)),
              ),
              child: Icon(icon, color: Colors.white, size: 27),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                boxname ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              flex: 2,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          formatAmount(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: Color(0xffF0B953),
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      const SizedBox(width: 4),

                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          currencyCode,
                          style: const TextStyle(
                            color: Color(0xffF0B953),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (fullBalanceText.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      fullBalanceText,
                      textAlign: TextAlign.end,
                      softWrap: true,
                      style: TextStyle(
                        color: Colors.white.withOpacity(.62),
                        fontSize: 8,
                        height: 1.35,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

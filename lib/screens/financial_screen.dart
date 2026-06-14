import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../controllers/dashboard_controller.dart';
import '../global controller/languages_controller.dart';
import '../widgets/custom_text.dart';

class FinancialScreen extends StatelessWidget {
  FinancialScreen({super.key});

  final languagesController = Get.find<LanguagesController>();
  final DashboardController dashboardController =
      Get.find<DashboardController>();
  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    final String formattedDate = DateFormat(
      "dd MMM yyyy",
    ).format(DateTime.now());

    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xff02153A),
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        backgroundColor: const Color(0xff02153A),
        elevation: 0.0,
        centerTitle: true,
        title: Text(
          languagesController.tr("FINANCIAL_REPORT"),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    Container(
                      width: screenWidth,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xff0B2A66), Color(0xff04163E)],
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(.08),
                          width: 1,
                        ),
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
                          _InfoRow(
                            title: languagesController.tr("DATE"),
                            value: formattedDate,
                          ),
                          const SizedBox(height: 10),
                          _InfoRow(
                            title: languagesController.tr("CURRENCY"),
                            value: box.read("currency_code")?.toString() ?? "",
                            isBadge: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    BalanceBox(
                      icon: Icons.account_balance_wallet_rounded,
                      boxname: languagesController.tr("BALANCE"),
                      balance: dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.balance
                          .toString(),
                    ),

                    const SizedBox(height: 10),

                    BalanceBox(
                      icon: Icons.shopping_cart_checkout_rounded,
                      boxname: languagesController.tr("SALE"),
                      balance: dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.totalSoldAmount
                          .toString(),
                    ),

                    const SizedBox(height: 10),

                    BalanceBox(
                      icon: Icons.trending_down_rounded,
                      boxname: languagesController.tr("DEBIT"),
                      balance: dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.totalSoldAmount
                          .toString(),
                    ),

                    const SizedBox(height: 10),

                    BalanceBox(
                      icon: Icons.trending_up_rounded,
                      boxname: languagesController.tr("PROFIT"),
                      balance: dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.totalRevenue
                          .toString(),
                    ),

                    const SizedBox(height: 10),

                    BalanceBox(
                      icon: Icons.payments_rounded,
                      boxname: languagesController.tr("LOAN_BALANCE"),
                      balance: dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.loanBalance
                          .toString(),
                    ),

                    const SizedBox(height: 10),

                    BalanceBox(
                      icon: Icons.monetization_on_rounded,
                      boxname: languagesController.tr("COMISSION"),
                      balance: dashboardController
                          .alldashboardData
                          .value
                          .data
                          ?.userInfo
                          ?.totalearning
                          .toString(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(.72),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          isBadge
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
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
              : Text(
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

class BalanceBox extends StatelessWidget {
  BalanceBox({super.key, required this.icon, this.boxname, this.balance});

  final IconData icon;
  final String? boxname;
  final String? balance;

  final box = GetStorage();

  String formatAmount(String? value) {
    final double amount = double.tryParse(value ?? '0') ?? 0.0;

    return NumberFormat.currency(
      locale: 'en_US',
      symbol: '',
      decimalDigits: 2,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final currencyCode = box.read("currency_code")?.toString() ?? '';

    return Container(
      height: 78,
      width: double.infinity,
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
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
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
                boxname ?? "",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(width: 8),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                box.read("currency_code") != "IRR"
                    ? Text(
                        formatAmount(balance),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      )
                    : Text(
                        NumberFormat('#,###', 'en_US').format(
                          int.parse(
                            (Decimal.parse(balance.toString()) *
                                    Decimal.parse('10000'))
                                .toBigInt()
                                .toString(),
                          ),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                const SizedBox(height: 3),
                Text(
                  currencyCode,
                  style: TextStyle(
                    color: Colors.white.withOpacity(.65),
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

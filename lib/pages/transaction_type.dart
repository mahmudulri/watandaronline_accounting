import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../controllers/dashboard_controller.dart';
import '../global controller/languages_controller.dart';
import '../routes/routes.dart';
import '../screens/commission_transfer_screen.dart';
import '../screens/hawala_currency_screen.dart';
import '../screens/hawala_list_screen.dart';
import '../screens/loan_screen.dart';
import '../utils/colors.dart';
import 'transactions.dart';

class TransactionsType extends StatefulWidget {
  const TransactionsType({super.key});

  @override
  State<TransactionsType> createState() => _TransactionsTypeState();
}

class _TransactionsTypeState extends State<TransactionsType> {
  final box = GetStorage();
  final LanguagesController languagesController = Get.put(
    LanguagesController(),
  );
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final dashboardController = Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff010E2A),

      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,

        backgroundColor: const Color(0xff010E2A),

        automaticallyImplyLeading: false,

        centerTitle: true,

        title: Text(
          languagesController.tr("TRANSACTIONS_TYPES"),

          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),

      body: GridView.builder(
        padding: const EdgeInsets.all(14),

        itemCount: 6,

        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,

          crossAxisSpacing: 14,
          mainAxisSpacing: 14,

          childAspectRatio: 0.98,
        ),

        itemBuilder: (context, index) {
          final items = [
            {
              "title": languagesController.tr("PAYMENT_RECEIPT_REQUEST"),

              "icon": "assets/icons/wallet.png",

              "color": const Color(0xff04B75D),

              "onTap": () => Get.toNamed(receiptScreen),
            },

            {
              "title": languagesController.tr("REQUES_LOAN_BALANCE"),

              "icon": "assets/icons/transactionsicon2.png",

              "color": const Color(0xff3498db),

              "onTap": () => Get.to(
                () => RequestLoanScreen(),
                transition: Transition.noTransition,
              ),
            },

            {
              "title": languagesController.tr("HAWALA"),

              "icon": "assets/icons/exchange.png",

              "color": const Color(0xffFE8F2D),

              "onTap": () => Get.to(
                () => HawalaListScreen(),
                transition: Transition.noTransition,
              ),
            },

            {
              "title": languagesController.tr("HAWALA_RATES"),

              "icon": "assets/icons/exchange-rate.png",

              "color": const Color(0xff4B7AFC),

              "onTap": () => Get.to(
                () => HawalaCurrencyScreen(),
                transition: Transition.noTransition,
              ),
            },

            {
              "title": languagesController.tr("BALANCE_TRANSACTIONS"),

              "icon": "assets/icons/transactionsicon2.png",

              "color": const Color(0xffDE4B5E),

              "onTap": () => Get.to(() => TransactionsPage()),
            },

            {
              "title": languagesController.tr("TRANSFER_COMISSION_TO_BALANCE"),

              "icon": "assets/icons/transactionsicon2.png",

              "color": const Color(0xff9b59b6),

              "onTap": () => Get.to(() => CommissionTransferScreen()),
            },
          ];

          final item = items[index];

          return premiumTransactionCard(
            title: item["title"] as String,

            icon: item["icon"] as String,

            color: item["color"] as Color,

            onTap: item["onTap"] as VoidCallback,
          );
        },
      ),
    );
  }

  Widget premiumTransactionCard({
    required String title,
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),

            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,

              colors: [Color(0xff0B2A66), Color(0xff04163E)],
            ),

            border: Border.all(color: Colors.white.withOpacity(.08)),

            boxShadow: [
              BoxShadow(
                color: color.withOpacity(.20),

                blurRadius: 14,
                spreadRadius: 1,

                offset: const Offset(0, 6),
              ),
            ],
          ),

          child: Stack(
            children: [
              /// GLOW EFFECT
              // Positioned(
              //   top: -25,
              //   right: -20,

              //   child: Container(
              //     height: 90,
              //     width: 90,

              //     decoration: BoxDecoration(
              //       shape: BoxShape.circle,

              //       color: color.withOpacity(.12),
              //     ),
              //   ),
              // ),
              Padding(
                padding: const EdgeInsets.all(14),

                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      /// ICON BOX
                      Container(
                        height: 78,
                        width: 78,

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),

                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(.10),

                              Colors.white.withOpacity(.03),
                            ],
                          ),

                          border: Border.all(
                            color: Colors.white.withOpacity(.08),
                          ),
                        ),

                        child: Center(
                          child: Container(
                            height: 58,
                            width: 58,

                            decoration: BoxDecoration(
                              shape: BoxShape.circle,

                              color: color.withOpacity(.12),
                            ),

                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(2),

                                child: Image.asset(
                                  icon,

                                  height: 26,
                                  width: 26,

                                  fit: BoxFit.contain,

                                  color: color,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// TITLE
                      Text(
                        title,

                        textAlign: TextAlign.center,

                        maxLines: 2,

                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          color: Colors.white,

                          fontSize: 13,

                          height: 1.35,

                          fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildTransactionCard({
    required String title,
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(icon, height: 40, width: 40, color: color),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

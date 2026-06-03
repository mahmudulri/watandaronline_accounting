import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/controllers/categories_list_controller.dart';
import 'package:watandaronline/controllers/country_list_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/controllers/language_controller.dart';
import 'package:watandaronline/controllers/sub_reseller_controller.dart';
import 'package:watandaronline/controllers/transaction_controller.dart';
import 'package:watandaronline/pages/more.dart';
import 'package:watandaronline/pages/orders.dart';
import 'package:watandaronline/pages/transactions.dart';

import 'package:watandaronline/pages/sub_reseller_screen.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/utils/colors.dart';

import 'controllers/order_list_controller.dart';
import 'controllers/page_controller.dart';
import 'global controller/languages_controller.dart';
import 'pages/homepage.dart';

import 'pages/transaction_type.dart';
import 'screens/change_pin.dart';

class BottomNavigationbar extends StatefulWidget {
  BottomNavigationbar({super.key});

  @override
  State<BottomNavigationbar> createState() => _BottomNavigationbarState();
}

class _BottomNavigationbarState extends State<BottomNavigationbar> {
  final box = GetStorage();
  int currentIndex = 0;
  MyPageController myPageController = Get.put(MyPageController());

  final orderlistController = Get.find<OrderlistController>();
  final transactionController = Get.find<TransactionController>();
  final historyController = Get.find<HistoryController>();
  final languagesController = Get.find<LanguagesController>();
  final subresellerController = Get.find<SubresellerController>();
  final countryListController = Get.find<CountryListController>();
  final categorisListController = Get.find<CategorisListController>();

  final PageStorageBucket bucket = PageStorageBucket();

  late Widget currentPage;

  PageController controller = PageController();

  @override
  void initState() {
    super.initState();
    currentPage = Homepage();
  }

  void nextpage(index) {
    setState(() {
      currentIndex = index;
      controller.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    Future<bool> showExitPopup() async {
      return await showDialog(
            //show confirm dialogue
            //the return value will be from "Yes" or "No" options
            context: context,
            builder: (context) => AlertDialog(
              title: Text(languagesController.tr("EXIT_APP")),
              content: Text(languagesController.tr("DO_YOU_WANT_TO_EXIT_APP")),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  //return false when click on "NO"
                  child: Text(languagesController.tr("NO")),
                ),
                ElevatedButton(
                  onPressed: () {
                    // await  exit(0);

                    SystemNavigator.pop();
                  },
                  //return true when click on "Yes"
                  child: Text(languagesController.tr("YES")),
                ),
              ],
            ),
          ) ??
          false; //if showDialouge had returned null, then return false
    }

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showExitPopup();
        return shouldExit;
      },
      child: Scaffold(
        backgroundColor: const Color(0xff02153A),
        body: PageStorage(bucket: bucket, child: currentPage),

        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),

            height: 82,

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),

              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,

                colors: [Color(0xff0B2A66), Color(0xff04163E)],
              ),

              border: Border.all(color: Colors.white.withOpacity(.08)),

              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(.25),
                  blurRadius: 15,
                  spreadRadius: 1,
                  offset: const Offset(0, 6),
                ),
              ],
            ),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,

              children: [
                bottomItem(
                  image: "assets/icons/homeicon.png",
                  title: languagesController.tr("HOME"),
                  index: 0,
                ),

                bottomItem(
                  image: "assets/icons/transactionsicon.png",
                  title: languagesController.tr("TRANSACTIONS"),
                  index: 1,
                ),

                /// CENTER BUTTON
                GestureDetector(
                  onTap: () {
                    categorisListController.nonsocialArray.clear();

                    categorisListController.fetchcategories();

                    Get.toNamed(newservicescreen);
                  },
                  child: Container(
                    height: 60,
                    width: 60,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      /// gold outer border glow
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xffF5D87A),
                          Color(0xffE8C355),
                          Color(0xffC9A227),
                        ],
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xffE8C355).withOpacity(.35),
                          blurRadius: 14,
                          spreadRadius: .5,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,

                        /// original blue inside
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xff1E5EFF), Color(0xff0A2F7A)],
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.18),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),

                bottomItem(
                  image: "assets/icons/notificationicon.png",
                  title: languagesController.tr("ORDERS"),
                  index: 2,
                ),

                bottomItem(
                  image: "assets/icons/sub_reseller.png",
                  title: languagesController.tr("SUB_RESELLER"),
                  index: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget bottomItem({
    required String image,
    required String title,
    required int index,
  }) {
    final bool isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          currentIndex = index;

          if (index == 0) {
            box.write("orderstatus", "");

            historyController.initialpage = 1;

            currentPage = Homepage();

            orderlistController.finalList.clear();

            orderlistController.initialpage = 1;
          } else if (index == 1) {
            categorisListController.nonsocialArray.clear();

            box.write("orderstatus", "");

            historyController.initialpage = 1;

            historyController.finalList.clear();

            currentPage = TransactionsType();

            transactionController.fetchTransactionData();
          } else if (index == 2) {
            categorisListController.nonsocialArray.clear();

            box.write("orderstatus", "");

            orderlistController.finalList.clear();

            orderlistController.initialpage = 1;

            historyController.finalList.clear();

            currentPage = OrderPage();

            orderlistController.fetchOrderlistdata();
          } else if (index == 3) {
            categorisListController.nonsocialArray.clear();

            box.write("orderstatus", "");

            orderlistController.finalList.clear();

            orderlistController.initialpage = 1;

            historyController.finalList.clear();

            historyController.initialpage = 1;

            currentPage = SubResellerScreen();

            subresellerController.fetchSubReseller();
          }
        });
      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),

        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Image.asset(
              image,
              height: 24,

              color: isSelected ? const Color(0xffF6C350) : Colors.white54,
            ),

            const SizedBox(height: 4),

            Text(
              title,

              style: TextStyle(
                color: isSelected ? const Color(0xffF6C350) : Colors.white54,

                fontSize: 10,

                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/controllers/categories_list_controller.dart';
import 'package:watandaronline/controllers/country_list_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/controllers/sub_reseller_controller.dart';
import 'package:watandaronline/controllers/transaction_controller.dart';
import 'package:watandaronline/pages/orders.dart';
import 'package:watandaronline/pages/sub_reseller_screen.dart';
import 'package:watandaronline/routes/routes.dart';

import 'controllers/order_list_controller.dart';
import 'controllers/page_controller.dart';
import 'global controller/languages_controller.dart';
import 'pages/homepage.dart';
import 'pages/transaction_type.dart';

class BottomNavigationbar extends StatefulWidget {
  const BottomNavigationbar({super.key});

  @override
  State<BottomNavigationbar> createState() => _BottomNavigationbarState();
}

class _BottomNavigationbarState extends State<BottomNavigationbar> {
  final GetStorage box = GetStorage();

  int currentIndex = 0;

  final MyPageController myPageController = Get.put(MyPageController());

  final OrderlistController orderlistController =
      Get.find<OrderlistController>();

  final TransactionController transactionController =
      Get.find<TransactionController>();

  final HistoryController historyController = Get.find<HistoryController>();

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  final SubresellerController subresellerController =
      Get.find<SubresellerController>();

  final CountryListController countryListController =
      Get.find<CountryListController>();

  final CategorisListController categorisListController =
      Get.find<CategorisListController>();

  final PageStorageBucket bucket = PageStorageBucket();

  late Widget currentPage;

  @override
  void initState() {
    super.initState();

    // Homepage-এর initState থেকেই Dashboard API call হবে।
    currentPage = Homepage();
  }

  Future<bool> _showExitPopup() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(languagesController.tr("EXIT_APP")),
          content: Text(languagesController.tr("DO_YOU_WANT_TO_EXIT_APP")),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text(languagesController.tr("NO")),
            ),
            ElevatedButton(
              onPressed: () {
                SystemNavigator.pop();
              },
              child: Text(languagesController.tr("YES")),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  void _changePage(int index) {
    // একই selected tab আবার চাপলেও Home হলে নতুন Homepage তৈরি হবে,
    // ফলে Homepage-এর initState থেকে Dashboard API আবার call হবে।
    setState(() {
      currentIndex = index;

      if (index == 0) {
        box.write("orderstatus", "");

        historyController.initialpage = 1;

        orderlistController.finalList.clear();
        orderlistController.initialpage = 1;

        // প্রতিবার নতুন instance তৈরি হচ্ছে।
        // তাই Homepage initState প্রতিবার execute হবে।
        currentPage = Homepage();
      } else if (index == 1) {
        categorisListController.nonsocialArray.clear();

        box.write("orderstatus", "");

        historyController.initialpage = 1;
        historyController.finalList.clear();

        currentPage = const TransactionsType();
      } else if (index == 2) {
        categorisListController.nonsocialArray.clear();

        box.write("orderstatus", "");

        orderlistController.finalList.clear();
        orderlistController.initialpage = 1;

        historyController.finalList.clear();

        currentPage = OrderPage();
      } else if (index == 3) {
        categorisListController.nonsocialArray.clear();

        box.write("orderstatus", "");

        orderlistController.finalList.clear();
        orderlistController.initialpage = 1;

        historyController.finalList.clear();
        historyController.initialpage = 1;

        currentPage = SubResellerScreen();
      }
    });

    // API calls setState-এর বাইরে রাখা হয়েছে,
    // যেন build চলাকালে Rx/update conflict না হয়।
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (index == 1) {
        transactionController.fetchTransactionData();
      } else if (index == 2) {
        orderlistController.fetchOrderlistdata();
      } else if (index == 3) {
        subresellerController.fetchSubReseller();
      }

      // index == 0 হলে এখানে Dashboard API call করব না।
      // Homepage-এর initState সেটা করবে।
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _showExitPopup,
      child: Scaffold(
        backgroundColor: const Color(0xff02153A),
        body: PageStorage(bucket: bucket, child: currentPage),
        bottomNavigationBar: SafeArea(
          child: Container(
            height: 82,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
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
                _bottomItem(
                  image: "assets/icons/homeicon.png",
                  title: languagesController.tr("HOME"),
                  index: 0,
                ),
                _bottomItem(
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

                _bottomItem(
                  image: "assets/icons/notificationicon.png",
                  title: languagesController.tr("ORDERS"),
                  index: 2,
                ),
                _bottomItem(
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

  Widget _bottomItem({
    required String image,
    required String title,
    required int index,
  }) {
    final bool isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        _changePage(index);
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

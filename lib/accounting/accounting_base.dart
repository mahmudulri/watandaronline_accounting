import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:watandaronline/accounting/pages/alltransactions.dart';
import 'package:watandaronline/accounting/pages/counter_party.dart';
import 'package:watandaronline/accounting/pages/inventory.dart';

import '../global controller/languages_controller.dart';
import '../utils/colors.dart';
import 'pages/offices.dart';

class AccountingBaseScreen extends StatefulWidget {
  const AccountingBaseScreen({super.key});

  @override
  State<AccountingBaseScreen> createState() => _AccountingBaseScreenState();
}

class _AccountingBaseScreenState extends State<AccountingBaseScreen> {
  final languagesController = Get.find<LanguagesController>();

  bool showMain = false;

  int currentIndex = 0;
  late Widget currentPage;

  final List<Widget> _pages = [
    Offices(),
    CounterParty(),
    Alltransactions(),
    Inventory(),
  ];

  @override
  void initState() {
    super.initState();
    currentPage = Offices();
    _showIntroAnimation();
  }

  void _showIntroAnimation() {
    setState(() => showMain = false);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => showMain = true);
      }
    });
  }

  Future<bool> _onWillPop() async {
    setState(() => showMain = false);
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Color(0xff3498db),
        body: AnimatedSwitcher(
          duration: Duration(milliseconds: 800),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            );
          },
          child: showMain ? _mainScaffold() : _introImage(),
        ),
      ),
    );
  }

  /// 🔹 Intro animation image
  Widget _introImage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/loties/accounting.json',
            key: ValueKey('intro'),
            width: 200,
            height: 300,
          ),
          Text(
            languagesController.tr("MY_ACCOUNTING"),
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Main accounting UI
  Widget _mainScaffold() {
    return Scaffold(
      body: currentPage,
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 67,
          decoration: const BoxDecoration(color: Color(0xFFC5E3FF)),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: BottomAppBar(
              elevation: 7,
              shape: const CircularNotchedRectangle(),
              notchMargin: 10,
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navItem(
                    icon: Icons.dashboard,
                    index: 0,
                    label: languagesController.tr("OFFICES"),
                    page: Offices(),
                  ),
                  _navItem(
                    icon: Icons.people_alt,
                    index: 1,
                    label: languagesController.tr("COUNTER_PARTY"),
                    page: CounterParty(),
                  ),
                  _navItem(
                    icon: Icons.swap_horiz,
                    index: 2,
                    label: languagesController.tr("TRANSACTIONS"),
                    page: Alltransactions(),
                  ),
                  _navItem(
                    icon: Icons.inventory_2,
                    index: 3,
                    label: languagesController.tr("INVENTORY"),
                    page: Inventory(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 Bottom nav item builder
  Widget _navItem({
    required IconData icon,
    required int index,
    required String label,
    required Widget page,
  }) {
    final isActive = currentIndex == index;

    return MaterialButton(
      minWidth: 40,
      onPressed: () {
        setState(() {
          currentIndex = index;
          currentPage = page;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isActive ? AppColors.defaultColor : Colors.black),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? AppColors.defaultColor : Colors.black,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

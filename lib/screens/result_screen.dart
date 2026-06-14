import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:watandaronline/routes/routes.dart';

import '../controllers/history_controller.dart';
import '../global controller/languages_controller.dart';

class ResultScreen extends StatelessWidget {
  ResultScreen({super.key});

  final historyController = Get.find<HistoryController>();
  final languagesController = Get.find<LanguagesController>();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: const Color(0xff02153A),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: Container(
              width: screenWidth,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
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
                    blurRadius: 18,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 115,
                    width: 115,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(.06),
                      border: Border.all(
                        color: Colors.white.withOpacity(.10),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(.20),
                          blurRadius: 18,
                          spreadRadius: 1,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      "assets/images/success.png",
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    languagesController.tr("SUCCESS"),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xff4DFF88),
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    languagesController.tr("ORDER_CREATED_SUCCESSFULLY"),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(.75),
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 28),

                  GestureDetector(
                    onTap: () {
                      historyController.finalList.clear();
                      historyController.initialpage = 1;
                      Get.toNamed(bottomnavscreen);
                    },
                    child: Container(
                      height: 56,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          colors: [Color(0xff1E5EFF), Color(0xff0A2F7A)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(.28),
                            blurRadius: 10,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          languagesController.tr("CLOSE"),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

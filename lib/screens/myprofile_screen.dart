import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:watandaronline/controllers/dashboard_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/utils/colors.dart';

import '../global controller/languages_controller.dart';
import '../widgets/myprofile_box_widget.dart';

class MyprofileScreen extends StatelessWidget {
  MyprofileScreen({super.key});

  final dashboardController = Get.find<DashboardController>();

  final historyController = Get.find<HistoryController>();

  final languagesController = Get.find<LanguagesController>();

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xff010E2A),
      appBar: AppBar(
        backgroundColor: const Color(0xff010E2A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            // historyController.finalList.clear();
            // historyController.initialpage = 1;
            Get.back();
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xffF0B953),
            size: 20,
          ),
        ),

        title: Text(
          languagesController.tr("PERSONAL_INFO"),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: .3,
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xffF0B953), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xffF0B953).withOpacity(.18),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: const Color(0xff04163E),
                  child: ClipOval(
                    child: Image.network(
                      dashboardController
                          .alldashboardData
                          .value
                          .data!
                          .userInfo!
                          .profileImageUrl
                          .toString(),
                      height: 110,
                      width: 110,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 110,
                          width: 110,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xff04163E),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: Color(0xffF0B953),
                            size: 55,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              MyProfileboxwidget(
                boxname: languagesController.tr("NAME"),
                title: dashboardController
                    .alldashboardData
                    .value
                    .data!
                    .userInfo!
                    .resellerName
                    .toString(),
              ),
              SizedBox(height: 5),
              MyProfileboxwidget(
                boxname: languagesController.tr("EMAIL"),
                title: dashboardController
                    .alldashboardData
                    .value
                    .data!
                    .userInfo!
                    .email
                    .toString(),
              ),
              SizedBox(height: 5),
              MyProfileboxwidget(
                boxname: languagesController.tr("PHONE_NUMBER"),
                title: dashboardController
                    .alldashboardData
                    .value
                    .data!
                    .userInfo!
                    .phone
                    .toString(),
              ),
              SizedBox(height: 5),
              MyProfileboxwidget(
                boxname: languagesController.tr("BALANCE"),
                title: dashboardController
                    .alldashboardData
                    .value
                    .data!
                    .userInfo!
                    .balance
                    .toString(),
              ),
              SizedBox(height: 5),
              MyProfileboxwidget(
                boxname: languagesController.tr("LOAN_BALANCE"),
                title: dashboardController
                    .alldashboardData
                    .value
                    .data!
                    .userInfo!
                    .loanBalance
                    .toString(),
              ),
              SizedBox(height: 5),
              MyProfileboxwidget(
                boxname: languagesController.tr("TOTAL_SOLD_AMOUNT"),
                title: dashboardController
                    .alldashboardData
                    .value
                    .data!
                    .totalSoldAmount
                    .toString(),
              ),
              SizedBox(height: 5),
              MyProfileboxwidget(
                boxname: languagesController.tr("TOTAL_REVENUE"),
                title: dashboardController
                    .alldashboardData
                    .value
                    .data!
                    .totalRevenue
                    .toString(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            // historyController.finalList.clear();
            // historyController.initialpage = 1;
            Get.back();
          },
          child: Icon(Icons.arrow_back, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 1.0,
        centerTitle: true,
        title: Text(
          languagesController.tr("PERSONAL_INFO"),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        // actions: [
        //   GestureDetector(
        //     onTap: () {
        //       Get.to(() => EditProfileScreen());
        //     },
        //     child: Icon(
        //       FontAwesomeIcons.penToSquare,
        //       color: Colors.black,
        //     ),
        //   ),
        //   SizedBox(
        //     width: 15,
        //   ),
        // ],
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              SizedBox(height: 20),
              CircleAvatar(
                radius: 55,
                backgroundColor: AppColors.defaultColor,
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
                        color: Colors.grey,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 80,
                        ),
                      );
                    },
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

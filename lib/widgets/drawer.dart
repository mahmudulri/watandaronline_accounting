import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:watandaronline/controllers/dashboard_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/controllers/iso_code_controller.dart';
import 'package:watandaronline/controllers/sign_in_controller.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/screens/sign_in_screen.dart';
import 'package:watandaronline/utils/colors.dart';
import 'package:watandaronline/widgets/profile_menu_widget.dart';
import '../global controller/languages_controller.dart';

class DrawerWidget extends StatefulWidget {
  DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  final box = GetStorage();

  final signInController = Get.find<SignInController>();
  final iscoCodeController = Get.find<IscoCodeController>();
  final languagesController = Get.find<LanguagesController>();
  final historyController = Get.find<HistoryController>();
  final dashboardController = Get.find<DashboardController>();

  whatsapp() async {
    var contact = "+93773735557";
    var androidUrl = "whatsapp://send?phone=$contact&text=Hi, I need some help";
    var iosUrl = "https://wa.me/$contact?text=${Uri.parse('')}";

    try {
      if (Platform.isIOS) {
        await launchUrl(Uri.parse(iosUrl));
      } else {
        await launchUrl(Uri.parse(androidUrl));
      }
    } on Exception {
      print("not found");
    }
  }

  bool isvisible = false;

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;

    return Container(
      color: Color(0xff02153A),

      height: screenHeight,
      width: screenWidth - 70,

      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),

          child: Obx(
            () => dashboardController.isLoading.value == false
                ? Column(
                    children: [
                      /// PROFILE CARD
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          width: screenWidth,

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),

                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,

                              colors: [Color(0xff0B2A66), Color(0xff04163E)],
                            ),

                            border: Border.all(
                              color: Colors.white.withOpacity(.08),
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(.20),

                                blurRadius: 12,
                                spreadRadius: 1,

                                offset: Offset(0, 5),
                              ),
                            ],
                          ),

                          child: Stack(
                            children: [
                              Positioned(
                                top: -20,
                                right: -20,

                                child: Container(
                                  height: 90,
                                  width: 90,

                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,

                                    color: Colors.white.withOpacity(.04),
                                  ),
                                ),
                              ),

                              Padding(
                                padding: EdgeInsets.all(18),

                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 48,

                                      backgroundColor: Colors.transparent,

                                      child: ClipOval(
                                        child: _buildUserProfile(),
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      dashboardController
                                          .alldashboardData
                                          .value
                                          .data!
                                          .userInfo!
                                          .resellerName
                                          .toString(),

                                      textAlign: TextAlign.center,

                                      style: GoogleFonts.rubik(
                                        color: Colors.white,

                                        fontSize: 19,

                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      dashboardController
                                          .alldashboardData
                                          .value
                                          .data!
                                          .userInfo!
                                          .email
                                          .toString(),

                                      textAlign: TextAlign.center,

                                      style: GoogleFonts.rubik(
                                        color: Colors.white70,

                                        fontSize: 13,

                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      /// MENU LIST
                      Expanded(
                        child: ListView(
                          children: [
                            premiumMenuItem(
                              title: languagesController.tr("PERSONAL_INFO"),

                              icon: Icons.person_rounded,

                              onTap: () {
                                Get.toNamed(myprofilescreen);
                              },
                            ),
                            premiumMenuItem(
                              title: languagesController.tr("ACCOUNTING"),

                              icon: Icons.account_balance,

                              onTap: () {
                                Get.toNamed(accounting);
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("SET_SALE_PRICE"),

                              icon: Icons.sell_rounded,

                              onTap: () {
                                Get.toNamed(sellingpricescreen);
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("COMMISSION_GROUP"),

                              icon: Icons.groups_rounded,

                              onTap: () {
                                Get.toNamed(commissiongroupscreen);
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("CHANGE_PIN"),

                              icon: Icons.pin_rounded,

                              onTap: () {
                                Get.toNamed(changepinscreen);
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("CHANGE_PASSWORD"),

                              icon: Icons.lock_rounded,

                              onTap: () {
                                Get.toNamed(changepasswordScreen);
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("HELP"),

                              icon: Icons.help_rounded,

                              onTap: () {
                                Get.toNamed(helpscreen);
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("CONTACTUS"),

                              icon: Icons.support_agent_rounded,

                              onTap: () {
                                whatsapp();
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("CHANGE_LANGUAGE"),

                              icon: Icons.language_rounded,

                              onTap: () {
                                showDialog(
                                  context: context,

                                  barrierColor: Colors.black.withOpacity(.65),

                                  builder: (context) {
                                    return Dialog(
                                      backgroundColor: Colors.transparent,

                                      insetPadding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),

                                      child: Container(
                                        height: 430,
                                        width: screenWidth,

                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),

                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,

                                            colors: [
                                              Color(0xff0B2A66),
                                              Color(0xff04163E),
                                            ],
                                          ),

                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                          ),

                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.blue.withOpacity(
                                                .25,
                                              ),

                                              blurRadius: 16,
                                              spreadRadius: 1,

                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),

                                        child: Stack(
                                          children: [
                                            /// GLOW EFFECT
                                            Positioned(
                                              top: -30,
                                              right: -30,

                                              child: Container(
                                                height: 120,
                                                width: 120,

                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,

                                                  color: Colors.white
                                                      .withOpacity(.04),
                                                ),
                                              ),
                                            ),

                                            Padding(
                                              padding: const EdgeInsets.all(18),

                                              child: Column(
                                                children: [
                                                  /// HEADER
                                                  Row(
                                                    children: [
                                                      Container(
                                                        height: 42,
                                                        width: 42,

                                                        decoration:
                                                            BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,

                                                              color: Colors
                                                                  .white
                                                                  .withOpacity(
                                                                    .08,
                                                                  ),
                                                            ),

                                                        child: const Icon(
                                                          Icons
                                                              .language_rounded,

                                                          color: Color(
                                                            0xffF6C350,
                                                          ),

                                                          size: 22,
                                                        ),
                                                      ),

                                                      const SizedBox(width: 12),

                                                      Expanded(
                                                        child: Text(
                                                          languagesController
                                                              .tr("LANGUAGES"),

                                                          style:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,

                                                                fontSize: 20,

                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                              ),
                                                        ),
                                                      ),

                                                      GestureDetector(
                                                        onTap: () {
                                                          Navigator.pop(
                                                            context,
                                                          );
                                                        },

                                                        child: Container(
                                                          height: 38,
                                                          width: 38,

                                                          decoration:
                                                              BoxDecoration(
                                                                shape: BoxShape
                                                                    .circle,

                                                                color: Colors
                                                                    .white
                                                                    .withOpacity(
                                                                      .08,
                                                                    ),
                                                              ),

                                                          child: const Icon(
                                                            Icons.close_rounded,

                                                            color:
                                                                Colors.white70,

                                                            size: 20,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  const SizedBox(height: 20),

                                                  /// LANGUAGE LIST
                                                  Expanded(
                                                    child: ListView.builder(
                                                      itemCount:
                                                          languagesController
                                                              .alllanguagedata
                                                              .length,

                                                      itemBuilder: (context, index) {
                                                        final data =
                                                            languagesController
                                                                .alllanguagedata[index];

                                                        return GestureDetector(
                                                          onTap: () {
                                                            final languageName =
                                                                data["name"]
                                                                    .toString();

                                                            final matched = languagesController
                                                                .alllanguagedata
                                                                .firstWhere(
                                                                  (lang) =>
                                                                      lang["name"] ==
                                                                      languageName,

                                                                  orElse: () => {
                                                                    "isoCode":
                                                                        "en",

                                                                    "direction":
                                                                        "ltr",
                                                                  },
                                                                );

                                                            final languageISO =
                                                                matched["isoCode"]!;

                                                            final languageDirection =
                                                                matched["direction"]!;

                                                            languagesController
                                                                .changeLanguage(
                                                                  languageName,
                                                                );

                                                            box.write(
                                                              "language",
                                                              languageName,
                                                            );

                                                            box.write(
                                                              "direction",
                                                              languageDirection,
                                                            );

                                                            Locale locale;

                                                            switch (languageISO) {
                                                              case "fa":
                                                                locale =
                                                                    const Locale(
                                                                      "fa",
                                                                      "IR",
                                                                    );
                                                                break;

                                                              case "ar":
                                                                locale =
                                                                    const Locale(
                                                                      "ar",
                                                                      "AE",
                                                                    );
                                                                break;

                                                              case "ps":
                                                                locale =
                                                                    const Locale(
                                                                      "ps",
                                                                      "AF",
                                                                    );
                                                                break;

                                                              case "tr":
                                                                locale =
                                                                    const Locale(
                                                                      "tr",
                                                                      "TR",
                                                                    );
                                                                break;

                                                              case "bn":
                                                                locale =
                                                                    const Locale(
                                                                      "bn",
                                                                      "BD",
                                                                    );
                                                                break;

                                                              case "en":
                                                              default:
                                                                locale =
                                                                    const Locale(
                                                                      "en",
                                                                      "US",
                                                                    );
                                                            }

                                                            setState(() {
                                                              EasyLocalization.of(
                                                                context,
                                                              )!.setLocale(
                                                                locale,
                                                              );
                                                            });

                                                            Navigator.pop(
                                                              context,
                                                            );
                                                          },

                                                          child: Container(
                                                            margin:
                                                                const EdgeInsets.only(
                                                                  bottom: 12,
                                                                ),

                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      14,

                                                                  vertical: 14,
                                                                ),

                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    22,
                                                                  ),

                                                              color: Colors
                                                                  .white
                                                                  .withOpacity(
                                                                    .05,
                                                                  ),

                                                              border: Border.all(
                                                                color: Colors
                                                                    .white
                                                                    .withOpacity(
                                                                      .08,
                                                                    ),
                                                              ),
                                                            ),

                                                            child: Row(
                                                              children: [
                                                                Container(
                                                                  height: 42,
                                                                  width: 42,

                                                                  decoration: BoxDecoration(
                                                                    shape: BoxShape
                                                                        .circle,

                                                                    gradient: const LinearGradient(
                                                                      colors: [
                                                                        Color(
                                                                          0xff1E5EFF,
                                                                        ),
                                                                        Color(
                                                                          0xff0A2F7A,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),

                                                                  child: Center(
                                                                    child: Text(
                                                                      data["fullname"]
                                                                          .toString()
                                                                          .substring(
                                                                            0,
                                                                            1,
                                                                          ),

                                                                      style: const TextStyle(
                                                                        color: Colors
                                                                            .white,

                                                                        fontWeight:
                                                                            FontWeight.w700,

                                                                        fontSize:
                                                                            18,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),

                                                                const SizedBox(
                                                                  width: 14,
                                                                ),

                                                                Expanded(
                                                                  child: Text(
                                                                    data["fullname"]
                                                                        .toString(),

                                                                    style: const TextStyle(
                                                                      color: Colors
                                                                          .white,

                                                                      fontSize:
                                                                          14,

                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                  ),
                                                                ),

                                                                const Icon(
                                                                  Icons
                                                                      .arrow_forward_ios_rounded,

                                                                  size: 16,

                                                                  color: Colors
                                                                      .white54,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                                showDialog(
                                  context: context,

                                  barrierColor: Colors.black.withOpacity(.65),

                                  builder: (context) {
                                    return Dialog(
                                      backgroundColor: Colors.transparent,

                                      insetPadding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),

                                      child: Container(
                                        height: 480,
                                        width: screenWidth,

                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),

                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,

                                            colors: [
                                              Color(0xff0B2A66),
                                              Color(0xff04163E),
                                            ],
                                          ),

                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                          ),

                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.blue.withOpacity(
                                                .25,
                                              ),

                                              blurRadius: 16,
                                              spreadRadius: 1,

                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),

                                        child: Stack(
                                          children: [
                                            /// GLOW EFFECT
                                            Positioned(
                                              top: -30,
                                              right: -30,

                                              child: Container(
                                                height: 120,
                                                width: 120,

                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,

                                                  color: Colors.white
                                                      .withOpacity(.04),
                                                ),
                                              ),
                                            ),

                                            Padding(
                                              padding: const EdgeInsets.all(18),

                                              child: Column(
                                                children: [
                                                  /// HEADER
                                                  Row(
                                                    children: [
                                                      Container(
                                                        height: 42,
                                                        width: 42,

                                                        decoration:
                                                            BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,

                                                              color: Colors
                                                                  .white
                                                                  .withOpacity(
                                                                    .08,
                                                                  ),
                                                            ),

                                                        child: Icon(
                                                          Icons
                                                              .language_rounded,

                                                          color: Color(
                                                            0xffF6C350,
                                                          ),

                                                          size: 22,
                                                        ),
                                                      ),

                                                      SizedBox(width: 12),

                                                      Expanded(
                                                        child: Text(
                                                          languagesController
                                                              .tr("LANGUAGES"),

                                                          style: TextStyle(
                                                            color: Colors.white,

                                                            fontSize: 20,

                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),

                                                      GestureDetector(
                                                        onTap: () {
                                                          Navigator.pop(
                                                            context,
                                                          );
                                                        },

                                                        child: Container(
                                                          height: 38,
                                                          width: 38,

                                                          decoration:
                                                              BoxDecoration(
                                                                shape: BoxShape
                                                                    .circle,

                                                                color: Colors
                                                                    .white
                                                                    .withOpacity(
                                                                      .08,
                                                                    ),
                                                              ),

                                                          child: Icon(
                                                            Icons.close_rounded,

                                                            color:
                                                                Colors.white70,

                                                            size: 20,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  SizedBox(height: 20),

                                                  /// LANGUAGE LIST
                                                  Expanded(
                                                    child: ListView.builder(
                                                      physics:
                                                          BouncingScrollPhysics(),
                                                      itemCount:
                                                          languagesController
                                                              .alllanguagedata
                                                              .length,

                                                      itemBuilder: (context, index) {
                                                        final data =
                                                            languagesController
                                                                .alllanguagedata[index];

                                                        return GestureDetector(
                                                          onTap: () {
                                                            final languageName =
                                                                data["name"]
                                                                    .toString();

                                                            final matched = languagesController
                                                                .alllanguagedata
                                                                .firstWhere(
                                                                  (lang) =>
                                                                      lang["name"] ==
                                                                      languageName,

                                                                  orElse: () => {
                                                                    "isoCode":
                                                                        "en",

                                                                    "direction":
                                                                        "ltr",
                                                                  },
                                                                );

                                                            final languageISO =
                                                                matched["isoCode"]!;

                                                            final languageDirection =
                                                                matched["direction"]!;

                                                            languagesController
                                                                .changeLanguage(
                                                                  languageName,
                                                                );

                                                            box.write(
                                                              "language",
                                                              languageName,
                                                            );

                                                            box.write(
                                                              "direction",
                                                              languageDirection,
                                                            );

                                                            Locale locale;

                                                            switch (languageISO) {
                                                              case "fa":
                                                                locale = Locale(
                                                                  "fa",
                                                                  "IR",
                                                                );
                                                                break;

                                                              case "ar":
                                                                locale = Locale(
                                                                  "ar",
                                                                  "AE",
                                                                );
                                                                break;

                                                              case "ps":
                                                                locale = Locale(
                                                                  "ps",
                                                                  "AF",
                                                                );
                                                                break;

                                                              case "tr":
                                                                locale = Locale(
                                                                  "tr",
                                                                  "TR",
                                                                );
                                                                break;

                                                              case "bn":
                                                                locale = Locale(
                                                                  "bn",
                                                                  "BD",
                                                                );
                                                                break;

                                                              case "en":
                                                              default:
                                                                locale = Locale(
                                                                  "en",
                                                                  "US",
                                                                );
                                                            }

                                                            setState(() {
                                                              EasyLocalization.of(
                                                                context,
                                                              )!.setLocale(
                                                                locale,
                                                              );
                                                            });

                                                            Navigator.pop(
                                                              context,
                                                            );
                                                          },

                                                          child: Container(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      14,
                                                                ),

                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    22,
                                                                  ),

                                                              color: Colors
                                                                  .white
                                                                  .withOpacity(
                                                                    .05,
                                                                  ),

                                                              border: Border.all(
                                                                color: Colors
                                                                    .white
                                                                    .withOpacity(
                                                                      .08,
                                                                    ),
                                                              ),
                                                            ),

                                                            child: Row(
                                                              children: [
                                                                Container(
                                                                  height: 38,
                                                                  width: 38,

                                                                  decoration: BoxDecoration(
                                                                    shape: BoxShape
                                                                        .circle,

                                                                    gradient: LinearGradient(
                                                                      colors: [
                                                                        Color(
                                                                          0xff1E5EFF,
                                                                        ),
                                                                        Color(
                                                                          0xff0A2F7A,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),

                                                                  child: Center(
                                                                    child: Text(
                                                                      data["fullname"]
                                                                          .toString()
                                                                          .substring(
                                                                            0,
                                                                            1,
                                                                          ),

                                                                      style: TextStyle(
                                                                        color: Colors
                                                                            .white,

                                                                        fontWeight:
                                                                            FontWeight.w700,

                                                                        fontSize:
                                                                            18,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),

                                                                SizedBox(
                                                                  width: 14,
                                                                ),

                                                                Expanded(
                                                                  child: Text(
                                                                    data["fullname"]
                                                                        .toString(),

                                                                    style: TextStyle(
                                                                      color: Colors
                                                                          .white,

                                                                      fontSize:
                                                                          14,

                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                  ),
                                                                ),

                                                                Icon(
                                                                  Icons
                                                                      .arrow_forward_ios_rounded,

                                                                  size: 15,

                                                                  color: Colors
                                                                      .white54,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );

                                Navigator.pop(context);
                              },
                            ),

                            premiumMenuItem(
                              title: languagesController.tr("LOG_OUT"),

                              icon: Icons.logout_rounded,

                              isLogout: true,

                              onTap: () {
                                setState(() {
                                  isvisible = !isvisible;
                                });
                              },
                            ),

                            if (isvisible)
                              Container(
                                margin: EdgeInsets.only(top: 12),

                                padding: EdgeInsets.all(16),

                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(22),

                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xff0B2A66),
                                      Color(0xff04163E),
                                    ],
                                  ),

                                  border: Border.all(
                                    color: Colors.white.withOpacity(.08),
                                  ),
                                ),

                                child: Column(
                                  children: [
                                    Text(
                                      languagesController.tr(
                                        "DO_YOU_WANT_TO_LOGOUT",
                                      ),

                                      textAlign: TextAlign.center,

                                      style: TextStyle(
                                        color: Colors.white,

                                        fontSize: 14,

                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    SizedBox(height: 16),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              historyController.finalList
                                                  .clear();

                                              Navigator.push(
                                                context,

                                                MaterialPageRoute(
                                                  builder: (context) {
                                                    return SignInScreen();
                                                  },
                                                ),
                                              );

                                              signInController
                                                  .usernameController
                                                  .clear();

                                              signInController
                                                  .passwordController
                                                  .clear();

                                              box.remove("userToken");

                                              signInController
                                                      .loginsuccess
                                                      .value =
                                                  true;
                                            },

                                            child: Container(
                                              height: 48,

                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(18),

                                                gradient: LinearGradient(
                                                  colors: [
                                                    Color(0xff1E5EFF),
                                                    Color(0xff0A2F7A),
                                                  ],
                                                ),
                                              ),

                                              child: Center(
                                                child: Text(
                                                  languagesController.tr("YES"),

                                                  style: TextStyle(
                                                    color: Colors.white,

                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        SizedBox(width: 12),

                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                isvisible = false;
                                              });
                                            },

                                            child: Container(
                                              height: 48,

                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(18),

                                                color: Colors.white.withOpacity(
                                                  .08,
                                                ),
                                              ),

                                              child: Center(
                                                child: Text(
                                                  languagesController.tr("NO"),

                                                  style: TextStyle(
                                                    color: Colors.white,

                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: CircularProgressIndicator(color: Color(0xffF6C350)),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserProfile() {
    final url = dashboardController
        .alldashboardData
        .value
        .data
        ?.userInfo
        ?.profileImageUrl;

    /// NO IMAGE
    if (url == null || url.isEmpty || url == "null") {
      return Container(
        height: 90,
        width: 90,

        decoration: BoxDecoration(
          shape: BoxShape.circle,

          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

            colors: [Color(0xff0B2A66), Color(0xff04163E)],
          ),

          border: Border.all(color: Colors.white.withOpacity(.10), width: 2),

          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(.25),
              blurRadius: 15,
              spreadRadius: 1,
              offset: Offset(0, 6),
            ),
          ],
        ),

        child: Stack(
          children: [
            /// GLOW EFFECT
            Positioned(
              top: -20,
              right: -15,

              child: Container(
                height: 70,
                width: 70,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  color: Colors.white.withOpacity(.06),
                ),
              ),
            ),

            /// ICON
            Center(
              child: Icon(
                Icons.menu_rounded,
                color: Color(0xffF6C350),
                size: 42,
              ),
            ),
          ],
        ),
      );
    }

    /// IMAGE EXISTS
    return Container(
      height: 90,
      width: 90,

      decoration: BoxDecoration(
        shape: BoxShape.circle,

        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [Color(0xff0B2A66), Color(0xff04163E)],
        ),

        border: Border.all(color: Colors.white.withOpacity(.10), width: 2),

        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(.25),
            blurRadius: 15,
            spreadRadius: 1,
            offset: Offset(0, 6),
          ),
        ],
      ),

      child: Padding(
        padding: EdgeInsets.all(4),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(100),

          child: Image.network(
            url,

            fit: BoxFit.cover,

            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Icon(
                  Icons.menu_rounded,
                  color: Color(0xffF6C350),
                  size: 42,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget premiumMenuItem({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        margin: EdgeInsets.only(bottom: 8),

        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),

          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

            colors: [Color(0xff0B2A66), Color(0xff04163E)],
          ),

          border: Border.all(color: Colors.white.withOpacity(.08)),

          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(.15),
              blurRadius: 5,
              spreadRadius: 1,
              offset: Offset(0, 4),
            ),
          ],
        ),

        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: isLogout
                    ? Colors.red.withOpacity(.15)
                    : Colors.white.withOpacity(.08),
              ),

              child: Icon(
                icon,

                color: isLogout ? Colors.redAccent : Color(0xffF6C350),

                size: 22,
              ),
            ),

            SizedBox(width: 14),

            Expanded(
              child: Text(
                title,

                style: TextStyle(
                  color: isLogout ? Colors.redAccent : Colors.white,

                  fontSize: 14,

                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,

              size: 16,

              color: Colors.white.withOpacity(.50),
            ),
          ],
        ),
      ),
    );
  }
}

class languageBox extends StatelessWidget {
  languageBox({super.key, this.lanName, this.onpressed});
  final String? lanName;
  final VoidCallback? onpressed;

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 50),
      child: GestureDetector(
        onTap: onpressed,
        child: Container(
          margin: EdgeInsets.only(bottom: 6),
          height: 40,
          width: screenWidth,
          decoration: BoxDecoration(
            color: Colors.lightBlue,
            border: Border.all(width: 1, color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              lanName.toString(),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

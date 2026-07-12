import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:watandaronline/controllers/country_list_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/controllers/sign_in_controller.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/utils/colors.dart';
import '../global controller/languages_controller.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final box = GetStorage();

  final signInController = Get.find<SignInController>();
  final languagesController = Get.find<LanguagesController>();
  final historyController = Get.find<HistoryController>();
  final countryListController = Get.find<CountryListController>();

  bool isPasswordVisible = false;

  Future<void> whatsapp() async {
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

  Future<void> loginNow(BuildContext context) async {
    historyController.initialpage = 1;

    if (signInController.usernameController.text.isEmpty ||
        signInController.passwordController.text.isEmpty) {
      Get.snackbar(
        languagesController.tr("ERROR"),
        languagesController.tr("FILL_THE_TEXT_FIELD"),
      );
    } else {
      print("Attempting login...");
      await signInController.signIn();

      if (signInController.loginsuccess.value == false) {
        countryListController.fetchCountryData();
        Get.toNamed(bottomnavscreen);

        if (box.read("direction") == "rtl") {
          setState(() {
            EasyLocalization.of(context)!.setLocale(const Locale('ar', 'AE'));
          });
        } else {
          setState(() {
            EasyLocalization.of(context)!.setLocale(const Locale('en', 'US'));
          });
        }
      } else {
        print("Navigation conditions not met.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;

    Future<bool> showExitPopup() async {
      return await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(languagesController.tr("EXIT_APP")),
              content: Text(languagesController.tr("DO_YOU_WANT_TO_EXIT_APP")),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(languagesController.tr("NO")),
                ),
                ElevatedButton(
                  onPressed: () {
                    exit(0);
                  },
                  child: Text(languagesController.tr("YES")),
                ),
              ],
            ),
          ) ??
          false;
    }

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: showExitPopup,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: const Color(0xff020B1A),

        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          toolbarHeight: 0,
        ),

        body: Container(
          height: screenHeight,
          width: screenWidth,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.2,
              colors: [Color(0xff0A2A5E), Color(0xff041230), Color(0xff020B1A)],
              stops: [0.0, 0.48, 1.0],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -180,
                left: -80,
                right: -80,
                child: Container(
                  height: 430,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xff1A5FD4).withOpacity(.28),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: -150,
                right: -120,
                child: Container(
                  height: 340,
                  width: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xff7C3AED).withOpacity(.18),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              const SizedBox(height: 18),

                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 34,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      const Color(0xff081941).withOpacity(.93),
                                      const Color(0xff030C23).withOpacity(.97),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: const Color(
                                      0xff326EDC,
                                    ).withOpacity(.22),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(.48),
                                      blurRadius: 55,
                                      offset: const Offset(0, 22),
                                    ),
                                    BoxShadow(
                                      color: const Color(
                                        0xff1450C8,
                                      ).withOpacity(.14),
                                      blurRadius: 80,
                                      offset: const Offset(0, 0),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      height: 88,
                                      width: 88,
                                      // decoration: BoxDecoration(
                                      //   shape: BoxShape.circle,
                                      //   boxShadow: [
                                      //     BoxShadow(
                                      //       color: const Color(
                                      //         0xff3282FF,
                                      //       ).withOpacity(.45),
                                      //       blurRadius: 28,
                                      //       spreadRadius: 1,
                                      //     ),
                                      //   ],
                                      // ),
                                      child: Image.asset(
                                        "assets/icons/logo.png",
                                        fit: BoxFit.contain,
                                      ),
                                    ),

                                    const SizedBox(height: 14),

                                    // Text(
                                    //   "Watandar Online",
                                    //   textAlign: TextAlign.center,
                                    //   style: GoogleFonts.rubik(
                                    //     color: Colors.white,
                                    //     fontSize: 25,
                                    //     fontWeight: FontWeight.w700,
                                    //     shadows: [
                                    //       Shadow(
                                    //         color: const Color(
                                    //           0xff4A9CFF,
                                    //         ).withOpacity(.45),
                                    //         blurRadius: 28,
                                    //       ),
                                    //     ],
                                    //   ),
                                    // ),

                                    // const SizedBox(height: 10),
                                    Text(
                                      languagesController.tr(
                                        "PLEASE_ENTER_DETAILS_TO_CONTINUE",
                                      ),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.rubik(
                                        color: const Color(
                                          0xffA0C3FF,
                                        ).withOpacity(.75),
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),

                                    const SizedBox(height: 28),

                                    _premiumTextField(
                                      controller:
                                          signInController.usernameController,
                                      hintText: languagesController.tr(
                                        "USERNAME",
                                      ),
                                      icon: Icons.person_outline_rounded,
                                      obscureText: false,
                                    ),

                                    const SizedBox(height: 14),

                                    _premiumTextField(
                                      controller:
                                          signInController.passwordController,
                                      hintText: languagesController.tr(
                                        "PASSWORD",
                                      ),
                                      icon: Icons.lock_outline_rounded,
                                      obscureText: !isPasswordVisible,
                                      suffix: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            isPasswordVisible =
                                                !isPasswordVisible;
                                          });
                                        },
                                        child: Icon(
                                          isPasswordVisible
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: const Color(
                                            0xff649BE6,
                                          ).withOpacity(.68),
                                          size: 21,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        languagesController.tr(
                                          "FORGOT_PASSWORD",
                                        ),
                                        style: GoogleFonts.rubik(
                                          color: const Color(
                                            0xff78AAFF,
                                          ).withOpacity(.82),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 24),

                                    GestureDetector(
                                      onTap: () async {
                                        await loginNow(context);
                                      },
                                      child: Container(
                                        height: 55,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xff4A6CF7),
                                              Color(0xff7C3AED),
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(
                                                0xff5050F0,
                                              ).withOpacity(.42),
                                              blurRadius: 24,
                                              offset: const Offset(0, 8),
                                            ),
                                            BoxShadow(
                                              color: const Color(
                                                0xff6432E6,
                                              ).withOpacity(.24),
                                              blurRadius: 42,
                                              offset: const Offset(0, 0),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Obx(
                                            () => Text(
                                              signInController
                                                          .isLoading
                                                          .value ==
                                                      false
                                                  ? languagesController.tr(
                                                      "SIGN_IN",
                                                    )
                                                  : languagesController.tr(
                                                      "PLEASE_WAIT",
                                                    ),
                                              style: GoogleFonts.rubik(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 17,
                                                letterSpacing: .4,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 26),

                                    Row(
                                      children: [
                                        Expanded(child: _dividerLine()),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                          child: Text(
                                            languagesController.tr("OR"),
                                            style: GoogleFonts.rubik(
                                              color: const Color(
                                                0xff789FE0,
                                              ).withOpacity(.62),
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Expanded(child: _dividerLine()),
                                      ],
                                    ),

                                    const SizedBox(height: 22),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: _premiumSocialButton(
                                            title: "Google",
                                            color: null,
                                            image:
                                                "assets/images/googleicon.png",
                                            onTap: () {
                                              print(box.read("direction"));
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _premiumSocialButton(
                                            title: "Apple",
                                            color: Colors.white,
                                            image:
                                                "assets/images/appleicon.png",
                                            onTap: () {},
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 28),

                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            whatsapp();
                                          },
                                          child: Container(
                                            height: 44,
                                            width: 44,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: const LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  Color(0xff25D366),
                                                  Color(0xff128C7E),
                                                ],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(
                                                    0xff25D366,
                                                  ).withOpacity(.35),
                                                  blurRadius: 18,
                                                  offset: const Offset(0, 6),
                                                ),
                                              ],
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(9),
                                              child: Image.asset(
                                                "assets/icons/whatsapp.png",
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 12),

                                        Expanded(
                                          child: Text(
                                            languagesController.tr("NEED_HELP"),
                                            style: GoogleFonts.rubik(
                                              color: const Color(
                                                0xffA0C3FF,
                                              ).withOpacity(.75),
                                              fontSize: 13.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 26),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            languagesController.tr(
                                              "DONT_HAVE_AN_ACCOUNT",
                                            ),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.rubik(
                                              color: const Color(
                                                0xffA0C3FF,
                                              ).withOpacity(.75),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        GestureDetector(
                                          onTap: () {
                                            Get.to(() => SignUpScreen());
                                          },
                                          child: Text(
                                            languagesController.tr("SIGN_UP"),
                                            style: GoogleFonts.rubik(
                                              color: const Color(0xffF5A623),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 28),
                            ],
                          ),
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

  Widget _authTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "17:23",
          style: GoogleFonts.rubik(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Row(
          children: [
            Icon(
              Icons.wifi_rounded,
              color: Colors.white.withOpacity(.9),
              size: 17,
            ),
            const SizedBox(width: 7),
            Icon(
              Icons.signal_cellular_4_bar_rounded,
              color: Colors.white.withOpacity(.9),
              size: 17,
            ),
            const SizedBox(width: 7),
            Icon(
              Icons.battery_full_rounded,
              color: Colors.white.withOpacity(.9),
              size: 19,
            ),
          ],
        ),
      ],
    );
  }

  Widget _premiumTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required bool obscureText,
    Widget? suffix,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xff061437).withOpacity(.82),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xff3269D2).withOpacity(.34)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff2864DC).withOpacity(.08),
            blurRadius: 18,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),

          Icon(icon, color: const Color(0xff649BE6).withOpacity(.72), size: 22),

          const SizedBox(width: 10),

          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              cursorColor: const Color(0xff4A9CFF),
              style: GoogleFonts.rubik(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                border: InputBorder.none,
                isDense: true,
                hintStyle: GoogleFonts.rubik(
                  color: const Color(0xff789FE0).withOpacity(.55),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),

          if (suffix != null) ...[
            const SizedBox(width: 8),
            suffix,
            const SizedBox(width: 14),
          ] else
            const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _dividerLine() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xff4678D2).withOpacity(.36),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _premiumSocialButton({
    required String title,
    required String image,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: const Color(0xff08163A).withOpacity(.78),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xff3264C8).withOpacity(.30)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(image, height: 21, width: 21, color: color),
            const SizedBox(width: 9),
            Text(
              title,
              style: GoogleFonts.rubik(
                color: const Color(0xffD0E0FF),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:watandaronline/bottom_nav_screen.dart';
import 'package:watandaronline/controllers/iso_code_controller.dart';
import 'package:watandaronline/controllers/language_controller.dart';
import 'package:watandaronline/controllers/slider_controller.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/screens/onboarding_screen.dart';
import 'package:watandaronline/utils/colors.dart';

import 'global controller/languages_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final box = GetStorage();
  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xff010E2A),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
    Future.delayed(Duration(seconds: 2), () => checkData());

    super.initState();
  }

  final languagesController = Get.find<LanguagesController>();
  final iscoCodeController = Get.find<IscoCodeController>();
  // final sliderController = Get.find<SliderController>();

  checkData() async {
    String languageShortName = box.read("language") ?? "Fa";

    // Find selected language details from the list
    final matchedLang = languagesController.alllanguagedata.firstWhere(
      (lang) => lang["name"] == languageShortName,
      orElse: () => {"isoCode": "fa", "direction": "rtl"},
    );

    final isoCode = matchedLang["isoCode"] ?? "fa";
    final direction = matchedLang["direction"] ?? "rtl";

    // Save language and direction
    box.write("language", languageShortName);
    box.write("direction", direction);

    // Load translations manually
    languagesController.changeLanguage(languageShortName);

    // Set EasyLocalization locale using proper region code
    Locale locale;
    switch (isoCode) {
      case "fa":
        locale = Locale("fa", "IR");
        break;
      case "en":
        locale = Locale("en", "US");
        break;
      case "ar":
        locale = Locale("ar", "AE");
        break;
      case "ps":
        locale = Locale("ps", "AF");
        break;
      case "tr":
        locale = Locale("tr", "TR");
        break;
      case "bn":
        locale = Locale("bn", "BD");
        break;
      default:
        locale = Locale("fa", "IR");
    }

    setState(() {
      EasyLocalization.of(context)!.setLocale(locale);
    });

    // If no token, go to onboarding
    if (box.read('userToken') == null) {
      Get.toNamed(signinscreen);
    } else {
      // Fetch initial data
      // sliderController.fetchSliderData();

      Get.toNamed(bottomnavscreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff010E2A),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff010E2A), Color(0xff04163E), Color(0xff010E2A)],
          ),
        ),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(.04),
                    border: Border.all(
                      color: const Color(0xffF0B953).withOpacity(.30),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xffF0B953).withOpacity(.15),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Image.asset("assets/icons/whitelogo.png"),
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  "WELCOME TO",
                  style: GoogleFonts.bebasNeue(
                    color: const Color(0xffF0B953),
                    fontSize: 30,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Text(
                  "Watandaronline",
                  style: GoogleFonts.bebasNeue(
                    color: Colors.white,
                    fontSize: 42,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Fast • Secure • Reliable",
                  style: TextStyle(
                    color: Colors.white.withOpacity(.65),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 30),

                Lottie.asset(
                  'assets/loties/loading-01.json',
                  height: 140,
                  width: 140,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 10),

                Text(
                  "Loading...",
                  style: TextStyle(
                    color: Colors.white.withOpacity(.60),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

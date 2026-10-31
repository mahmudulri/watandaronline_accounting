import 'dart:async';
import 'package:badges/badges.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:decimal/decimal.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart';
import 'package:number_to_words_english/number_to_words_english.dart';
import 'package:watandaronline/controllers/bundles_controller.dart';
import 'package:watandaronline/controllers/categories_list_controller.dart';
import 'package:watandaronline/controllers/country_list_controller.dart';
import 'package:watandaronline/controllers/dashboard_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/controllers/service_controller.dart';
import 'package:watandaronline/controllers/slider_controller.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/screens/financial_screen.dart';
import 'package:watandaronline/widgets/drawer.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import '../controllers/company_controller.dart';
import '../controllers/currency_controller_new.dart';
import '../controllers/notification_controller.dart';
import '../controllers/recharge_config_controller.dart';
import '../controllers/setting_controller.dart';
import '../global controller/languages_controller.dart';

class Homepage extends StatefulWidget {
  Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // final TimeZoneController timeZoneController = Get.put(TimeZoneController());

  final box = GetStorage();
  int currentindex = 0;

  final List<String> imageList = [
    "assets/icons/social-media1.png",
    "assets/icons/intcall.png",
    "assets/icons/social-media3.png",
    "assets/icons/social-media4.png",
    "assets/icons/social-media5.png",
    "assets/icons/social-media6.png",
    "assets/icons/social-media7.png",
  ];
  bool _showEmptyState = false;
  String checkData = '';

  CompanyController companyController = Get.put(CompanyController());
  CurrencyController currencyController = Get.put(CurrencyController());

  int currentSliderindex = 0;
  Timer? _timer;

  void _startAutoSlide() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;

      final ads =
          dashboardController
              .alldashboardData
              .value
              .data
              ?.advertisementSliders ??
          [];

      if (ads.isEmpty) return;

      _safeSetState(() {
        currentSliderindex = (currentSliderindex + 1) % ads.length;
      });
    });
  }

  void _safeSetState(VoidCallback callback) {
    if (!mounted) return;

    final phase = WidgetsBinding.instance.schedulerPhase;

    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      setState(callback);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(callback);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    _startAutoSlide();
    _checkforUpdate();
    currencyController.fetchCurrency();
    companyController.fetchCompany();
    configController.fetchrechargeConfig();
    historyController.fetchHistory();

    categorisListController.nonsocialArray.clear();
    categorisListController.fetchcategories();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      dashboardController.fetchDashboardData();
    });
  }

  final dashboardController = Get.find<DashboardController>();
  final countryListController = Get.find<CountryListController>();
  final historyController = Get.find<HistoryController>();
  final languagesController = Get.find<LanguagesController>();
  // final sliderController = Get.find<SliderController>();
  final categorisListController = Get.find<CategorisListController>();
  final bundleController = Get.find<BundleController>();
  final settingController = Get.find<SettingController>();
  final configController = Get.find<RechargeConfigController>();
  final notificationController = Get.find<NotificationController>();
  final serviceController = Get.find<ServiceController>();

  final ScrollController scrollController = ScrollController();

  final AdvancedDrawerController advancedDrawerController =
      AdvancedDrawerController();

  Future<void> _checkforUpdate() async {
    print("checking");

    try {
      final info = await InAppUpdate.checkForUpdate();

      if (!mounted) return;

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        print("update available");
        _update();
      }
    } catch (error) {
      print(error.toString());
    }
  }

  void _update() async {
    print("Updating");
    await InAppUpdate.startFlexibleUpdate();
    InAppUpdate.completeFlexibleUpdate().then((_) {}).catchError((error) {
      print(error.toString());
    });
  }

  String getShortBalanceInWords(
    String fullText,
    LanguagesController languagesController,
  ) {
    final units = [
      languagesController.tr("NUMBER_BILLION"),
      languagesController.tr("NUMBER_MILLION"),
      languagesController.tr("NUMBER_THOUSAND"),
      languagesController.tr("NUMBER_HUNDRED"),
    ];

    for (final unit in units) {
      final unitIndex = fullText.toLowerCase().indexOf(unit.toLowerCase());

      if (unitIndex != -1) {
        final endIndex = unitIndex + unit.length;

        return fullText.substring(0, endIndex).trim();
      }
    }

    final words = fullText.trim().split(RegExp(r'\s+'));

    return words.isNotEmpty ? words.first : fullText;
  }

  String numberToLocalizedWords({
    required int integerValue,
    required String decimalValue,
    required LanguagesController languagesController,
  }) {
    final integerWords = _convertIntegerToWords(
      integerValue,
      languagesController,
    );

    final normalizedDecimal = decimalValue.padRight(2, '0').substring(0, 2);

    final decimalWords = normalizedDecimal
        .split('')
        .map((digit) => languagesController.tr('NUMBER_$digit'))
        .join(' ');

    return '$integerWords '
        '${languagesController.tr("NUMBER_POINT")} '
        '$decimalWords';
  }

  String _convertIntegerToWords(
    int number,
    LanguagesController languagesController,
  ) {
    if (number == 0) {
      return languagesController.tr('NUMBER_0');
    }

    if (number < 0) {
      return '${languagesController.tr("NUMBER_MINUS")} '
          '${_convertIntegerToWords(number.abs(), languagesController)}';
    }

    final parts = <String>[];

    if (number >= 1000000000) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 1000000000, languagesController)} ${languagesController.tr("NUMBER_BILLION")}',
      );

      number %= 1000000000;
    }

    if (number >= 1000000) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 1000000, languagesController)} ${languagesController.tr("NUMBER_MILLION")}',
      );

      number %= 1000000;
    }

    if (number >= 1000) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 1000, languagesController)} ${languagesController.tr("NUMBER_THOUSAND")}',
      );

      number %= 1000;
    }

    if (number >= 100) {
      parts.add(
        '${_convertIntegerToWords(number ~/ 100, languagesController)} ${languagesController.tr("NUMBER_HUNDRED")}',
      );

      number %= 100;
    }

    if (number > 0) {
      parts.add(_convertBelowHundred(number, languagesController));
    }

    return parts.join(' ');
  }

  String _convertBelowHundred(
    int number,
    LanguagesController languagesController,
  ) {
    if (number < 20) {
      return languagesController.tr('NUMBER_$number');
    }

    final tens = (number ~/ 10) * 10;
    final ones = number % 10;

    if (ones == 0) {
      return languagesController.tr('NUMBER_$tens');
    }

    return '${languagesController.tr("NUMBER_$tens")} '
        '${languagesController.tr("NUMBER_$ones")}';
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return AdvancedDrawer(
      drawer: DrawerWidget(),
      backdropColor: Colors.black,
      controller: advancedDrawerController,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xff010E2A),
        body: Container(
          height: screenHeight,
          width: screenWidth,
          child: Stack(
            children: [
              Column(
                children: [
                  SizedBox(height: 28),
                  Container(
                    height: 170,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/images/head.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Obx(() {
                          final dashboardData =
                              dashboardController.alldashboardData.value.data;

                          if (dashboardData == null) {
                            return const SizedBox.shrink();
                          }

                          final balanceString =
                              dashboardData.balance?.toString() ?? "0";

                          final balance = double.tryParse(balanceString) ?? 0.0;

                          final currencyCode =
                              box
                                  .read("currency_code")
                                  ?.toString()
                                  .toUpperCase() ??
                              "";

                          // Digit সব currency-এর জন্য original balance
                          final formattedBalance = NumberFormat(
                            '#,##0.00',
                            'en_US',
                          ).format(balance);

                          final fixedBalance = balance
                              .toStringAsFixed(2)
                              .split('.');

                          final integerPart =
                              int.tryParse(fixedBalance.first) ?? 0;

                          final decimalPart = fixedBalance.length > 1
                              ? fixedBalance.last
                              : "00";

                          final int wordIntegerValue;

                          if (currencyCode == "IRR") {
                            // শুধু letter/word-এর integer অংশ 1000 দিয়ে multiply হবে
                            wordIntegerValue = integerPart * 1000;
                          } else {
                            wordIntegerValue = integerPart;
                          }

                          final balanceInWords = numberToLocalizedWords(
                            integerValue: wordIntegerValue,
                            decimalValue: decimalPart,
                            languagesController: languagesController,
                          );

                          final fullBalanceText = balanceInWords.toString();

                          final shortBalanceText = getShortBalanceInWords(
                            fullBalanceText,
                            languagesController,
                          );

                          final hasMoreText =
                              shortBalanceText.length <
                              fullBalanceText.trim().length;

                          return Positioned(
                            top: 50,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          formattedBalance,
                                          style: const TextStyle(
                                            color: Color(0xffF0B953),
                                            fontSize: 25,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          currencyCode,
                                          style: const TextStyle(
                                            color: Color(0xffF0B953),
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 30,
                                      ),
                                      child: Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text: shortBalanceText,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                              ),
                                            ),

                                            if (hasMoreText) ...[
                                              const TextSpan(
                                                text: " ... ",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              WidgetSpan(
                                                alignment:
                                                    PlaceholderAlignment.middle,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    Get.to(
                                                      () => FinancialScreen(),
                                                    );
                                                  },
                                                  child: Text(
                                                    languagesController.tr(
                                                      "CLICK_ME",
                                                    ),
                                                    style: const TextStyle(
                                                      color: Colors.amber,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      decoration: TextDecoration
                                                          .underline,
                                                      decorationColor:
                                                          Colors.amber,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          child: SizedBox(
                            height: 60,
                            width: screenWidth,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          drawerController();
                                        },
                                        child: Obx(() {
                                          final userInfo = dashboardController
                                              .alldashboardData
                                              .value
                                              .data
                                              ?.userInfo;

                                          final imageUrl =
                                              userInfo?.profileImageUrl
                                                  ?.toString() ??
                                              "";

                                          if (imageUrl.isEmpty ||
                                              imageUrl == "null") {
                                            return Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: const Color(
                                                    0xffF0B953,
                                                  ),
                                                  width: 2,
                                                ),
                                              ),
                                              child: const CircleAvatar(
                                                radius: 15,
                                                backgroundColor: Colors.white,
                                              ),
                                            );
                                          }

                                          return Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: const Color(0xffF0B953),
                                                width: 2,
                                              ),
                                            ),
                                            child: CircleAvatar(
                                              radius: 15,
                                              backgroundColor: Colors.grey,
                                              backgroundImage:
                                                  CachedNetworkImageProvider(
                                                    imageUrl,
                                                  ),
                                            ),
                                          );
                                        }),
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Obx(() {
                                          final resellerName =
                                              dashboardController
                                                  .alldashboardData
                                                  .value
                                                  .data
                                                  ?.userInfo
                                                  ?.resellerName
                                                  ?.toString() ??
                                              "";

                                          return Text(
                                            resellerName == "null"
                                                ? ""
                                                : resellerName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.rubik(
                                              color: const Color(0xffF0B953),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          );
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    Get.to(() => FinancialScreen());
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        width: 1,
                                        color: const Color(
                                          0xffF0B953,
                                        ).withOpacity(0.80),
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        languagesController.tr(
                                          "FINANCIAL_REPORT",
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: const Color(
                                            0xffF0B953,
                                          ).withOpacity(0.80),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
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
                  SizedBox(height: 5),
                  GestureDetector(
                    onTap: () {
                      if (countryListController.finalCountryList.isNotEmpty) {
                        var afghanistan = countryListController.finalCountryList
                            .firstWhere(
                              (country) =>
                                  country['country_name'] == "Afghanistan",
                              orElse: () => null,
                            );

                        if (afghanistan != null) {
                          print(
                            "The ID for Afghanistan is: ${afghanistan['id']}",
                          );
                          box.write("country_id", "${afghanistan['id']}");
                          box.write("maxlength", "10");
                        } else {
                          print("Afghanistan not found in the list");
                        }
                      } else {
                        print("Country list is empty.");
                      }

                      Get.toNamed(customrechargescreen);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        height: 50,
                        width: screenWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: Colors.white.withOpacity(.06),

                          /// slim gold 3D light border
                          border: Border.all(
                            color: const Color(0xffE8C355).withOpacity(.50),
                            width: 2,
                          ),

                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xffE8C355).withOpacity(.10),
                              blurRadius: 10,
                              spreadRadius: .2,
                              offset: const Offset(0, 2),
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(.18),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),

                            /// inner top light for 3D feel
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xffF5D87A).withOpacity(.08),
                                Colors.white.withOpacity(.02),
                                Colors.black.withOpacity(.03),
                              ],
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.flash_on_rounded,
                                color: const Color(0xffE8C355).withOpacity(.75),
                                size: 20,
                              ),

                              const SizedBox(width: 10),

                              Obx(
                                () => Text(
                                  languagesController.tr("DIRECT_RECHARGE"),
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(.82),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 5),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: BouncingScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 130),
                      child: Obx(
                        () => categorisListController.isLoading.value == false
                            ? Padding(
                                padding: EdgeInsets.symmetric(horizontal: 14),
                                child: GridView.builder(
                                  padding: EdgeInsets.all(0),
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        crossAxisSpacing: 7,
                                        mainAxisSpacing: 7,
                                        childAspectRatio: .70,
                                      ),
                                  itemCount: categorisListController
                                      .finalArrayCatList
                                      .length,
                                  itemBuilder: (context, index) {
                                    final data = categorisListController
                                        .finalArrayCatList[index];

                                    final List<List<Color>> cardGradients = [
                                      [
                                        Color(0xff3B1A8C),
                                        Color(0xff2A0D6B),
                                        Color(0xff1E0850),
                                      ],
                                      [
                                        Color(0xff0D4A5C),
                                        Color(0xff082F3B),
                                        Color(0xff051E26),
                                      ],
                                      [
                                        Color(0xff0C4A28),
                                        Color(0xff072D18),
                                        Color(0xff041A0E),
                                      ],
                                      [Color(0xff0A3D4A), Color(0xff062530)],
                                      [
                                        Color(0xff3D2800),
                                        Color(0xff261800),
                                        Color(0xff150D00),
                                      ],
                                      [Color(0xff1A1060), Color(0xff0F0940)],
                                      [Color(0xff083840), Color(0xff042228)],
                                      [Color(0xff0A3D55), Color(0xff052433)],
                                      [Color(0xff0C4028), Color(0xff072818)],
                                    ];

                                    final gradientColors =
                                        cardGradients[index %
                                            cardGradients.length];

                                    final bool isNonSocial =
                                        data["type"] == "nonsocial";

                                    return GestureDetector(
                                      onTap: () {
                                        serviceController.reserveDigit.clear();
                                        bundleController.finalList.clear();

                                        box.write(
                                          "maxlength",
                                          data["phoneNumberLength"],
                                        );
                                        box.write("validity_type", "");
                                        box.write("company_id", "");
                                        box.write("search_tag", "");
                                        box.write(
                                          "country_id",
                                          data["countryId"],
                                        );
                                        box.write(
                                          "service_category_id",
                                          data["categoryId"],
                                        );
                                        box.write(
                                          "catName",
                                          data["categoryName"],
                                        );

                                        bundleController.initialpage = 1;

                                        if (data["type"] == "social") {
                                          Get.toNamed(socialrechargescreen);
                                        } else {
                                          box.write(
                                            "catName",
                                            data["categoryName"],
                                          );
                                          box.write(
                                            "flagimageurl",
                                            data["countryImage"],
                                          );
                                          Get.toNamed(rechargescreen);
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: gradientColors,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: gradientColors.first
                                                  .withOpacity(.45),
                                              blurRadius: 18,
                                              spreadRadius: 0,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            8,
                                            10,
                                            8,
                                            10,
                                          ),
                                          child: Column(
                                            children: [
                                              /// IMAGE PART - fixed area
                                              Expanded(
                                                flex: 5,
                                                child: Center(
                                                  child: isNonSocial
                                                      ? Container(
                                                          height: 48,
                                                          width: 48,
                                                          decoration: BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            border: Border.all(
                                                              color: Colors
                                                                  .white
                                                                  .withValues(
                                                                    alpha: .22,
                                                                  ),
                                                              width: 2.5,
                                                            ),
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: Colors
                                                                    .black
                                                                    .withValues(
                                                                      alpha:
                                                                          .35,
                                                                    ),
                                                                blurRadius: 12,
                                                                offset:
                                                                    const Offset(
                                                                      0,
                                                                      2,
                                                                    ),
                                                              ),
                                                            ],
                                                            image: DecorationImage(
                                                              image: NetworkImage(
                                                                data["countryImage"]
                                                                        ?.toString() ??
                                                                    "",
                                                              ),
                                                              fit: BoxFit.cover,
                                                            ),
                                                          ),
                                                        )
                                                      : ClipOval(
                                                          child: Container(
                                                            height: 48,
                                                            width: 48,
                                                            decoration: BoxDecoration(
                                                              image: DecorationImage(
                                                                image: AssetImage(
                                                                  imageList[index %
                                                                      imageList
                                                                          .length],
                                                                ),
                                                              ),
                                                              border: Border.all(
                                                                color: Colors
                                                                    .white
                                                                    .withValues(
                                                                      alpha:
                                                                          .22,
                                                                    ),
                                                                width: 2.5,
                                                              ),
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                            // child: Image.asset(
                                                            //   imageList[index],
                                                            //   fit: BoxFit.fill,
                                                            // ),
                                                          ),
                                                        ),
                                                ),
                                              ),

                                              /// NAME PART - fixed area
                                              Expanded(
                                                flex: 4,
                                                child: Center(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 2,
                                                        ),
                                                    child: Text(
                                                      data["categoryName"]
                                                          .toString(),
                                                      textAlign:
                                                          TextAlign.center,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13,
                                                        height: 1.20,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),

                                              /// UNDERLINE PART - fixed area
                                              SizedBox(
                                                height: 10,
                                                child: Center(
                                                  child: Container(
                                                    height: 2,
                                                    width: 30,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            2,
                                                          ),
                                                      gradient:
                                                          const LinearGradient(
                                                            colors: [
                                                              Colors
                                                                  .transparent,
                                                              Color(0xffE8C355),
                                                              Colors
                                                                  .transparent,
                                                            ],
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: Container(
                  height: 110,
                  width: screenWidth,

                  child: Obx(() {
                    final ads =
                        dashboardController
                            .alldashboardData
                            .value
                            .data
                            ?.advertisementSliders ??
                        [];

                    if (ads.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final safeIndex = currentSliderindex >= ads.length
                        ? 0
                        : currentSliderindex;

                    final data = ads[safeIndex];
                    final imageUrl = data.adSliderImageUrl?.toString() ?? "";

                    if (imageUrl.isEmpty || imageUrl == "null") {
                      return const SizedBox.shrink();
                    }

                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),

                      child: Container(
                        key: ValueKey(data.id ?? safeIndex),
                        margin: const EdgeInsets.symmetric(horizontal: 12),

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),

                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xff0B2A66), Color(0xff04163E)],
                          ),

                          border: Border.all(
                            color: const Color(0xffF0B953).withOpacity(.65),
                            width: 1.6,
                          ),

                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xffF0B953).withOpacity(.12),
                              blurRadius: 18,
                              spreadRadius: 1,
                              offset: const Offset(0, 4),
                            ),

                            BoxShadow(
                              color: Colors.blue.withOpacity(.18),
                              blurRadius: 18,
                              spreadRadius: 1,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),

                        child: Padding(
                          padding: const EdgeInsets.all(4),

                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: Colors.white.withOpacity(.06),
                              ),
                            ),

                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(26),

                              child: Stack(
                                fit: StackFit.expand,

                                children: [
                                  CachedNetworkImage(
                                    imageUrl: imageUrl,
                                    fit: BoxFit.fill,
                                  ),

                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          Colors.black.withOpacity(.45),
                                          Colors.black.withOpacity(.08),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),

                                  /// Premium Shine Effect
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      height: 30,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.white.withOpacity(.12),
                                            Colors.transparent,
                                          ],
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
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void drawerController() {
    advancedDrawerController.showDrawer();
  }
}

//-------------------------------------------------------------------------

Widget premiumStatCard({
  required String title,
  required String icon,
  required String amount,
  required String currency,
  required Color glowColor,
}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Container(
      height: 90,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),

        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [Color(0xff0B2A66), Color(0xff04163E)],
        ),

        border: Border.all(color: Colors.white.withOpacity(.08)),

        boxShadow: [
          BoxShadow(
            color: glowColor.withOpacity(.22),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,

            child: Container(
              height: 80,
              width: 80,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: glowColor.withOpacity(.12),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),

                        color: Colors.white.withOpacity(.08),
                      ),

                      child: Image.asset(icon, height: 18, color: Colors.white),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        title,

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,

                  children: [
                    Expanded(
                      child: Text(
                        NumberFormat.currency(
                          locale: 'en_US',
                          symbol: '',
                          decimalDigits: 2,
                        ).format(double.tryParse(amount) ?? 0.0),

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    const SizedBox(width: 5),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),

                      child: Text(
                        currency,

                        style: TextStyle(
                          color: glowColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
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
  );
}

Widget premiumDoubleCard({
  required String title,
  required String icon,
  required String topLabel,
  required String topAmount,
  required String bottomLabel,
  required String bottomAmount,
  required String currency,
  required Color glowColor,
}) {
  return Container(
    height: 130,

    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),

      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,

        colors: [Color(0xff0B2A66), Color(0xff04163E)],
      ),

      border: Border.all(color: Colors.white.withOpacity(.08)),

      boxShadow: [
        BoxShadow(
          color: glowColor.withOpacity(.20),
          blurRadius: 12,
          spreadRadius: 1,
          offset: const Offset(0, 5),
        ),
      ],
    ),

    child: Padding(
      padding: const EdgeInsets.all(14),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),

                  color: Colors.white.withOpacity(.08),
                ),

                child: Image.asset(icon, height: 18, color: Colors.white),
              ),

              const SizedBox(width: 8),

              Text(
                title,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          premiumRow(
            label: topLabel,
            amount: topAmount,
            currency: currency,
            color: glowColor,
          ),

          const SizedBox(height: 10),

          premiumRow(
            label: bottomLabel,
            amount: bottomAmount,
            currency: currency,
            color: Colors.white70,
          ),
        ],
      ),
    ),
  );
}

Widget premiumRow({
  required String label,
  required String amount,
  required String currency,
  required Color color,
}) {
  return Row(
    children: [
      Expanded(
        child: Text(
          label,

          style: TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      Text(
        NumberFormat.currency(
          locale: 'en_US',
          symbol: '',
          decimalDigits: 2,
        ).format(double.tryParse(amount) ?? 0.0),

        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),

      const SizedBox(width: 4),

      Text(
        currency,

        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

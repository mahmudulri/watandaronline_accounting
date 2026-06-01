import 'dart:async';
import 'package:badges/badges.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:watandaronline/accounting/accounting_base.dart';
import 'package:watandaronline/controllers/bundles_controller.dart';
import 'package:watandaronline/controllers/categories_list_controller.dart';
import 'package:watandaronline/controllers/country_list_controller.dart';
import 'package:watandaronline/controllers/dashboard_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/controllers/language_controller.dart';
import 'package:watandaronline/controllers/service_controller.dart';
import 'package:watandaronline/controllers/slider_controller.dart';
import 'package:watandaronline/helpers/language_helper.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/screens/order_details_screen.dart';
import 'package:watandaronline/screens/recharge_screen.dart';
import 'package:watandaronline/screens/social_recharge_screen.dart';
import 'package:watandaronline/utils/colors.dart';
import 'package:watandaronline/widgets/custom_text.dart';
import 'package:watandaronline/widgets/drawer.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:badges/badges.dart' as badges;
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
    "assets/icons/intcall.jpeg",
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
          sliderController.allsliderlist.value.data?.advertisements ?? [];

      if (ads.isEmpty) return;

      setState(() {
        currentSliderindex = (currentSliderindex + 1) % ads.length;
      });
    });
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
    _startAutoSlide();
    _checkforUpdate();
    currencyController.fetchCurrency();
    companyController.fetchCompany();
    configController.fetchrechargeConfig();
    historyController.fetchHistory();
    categorisListController.nonsocialArray.clear();
    categorisListController.fetchcategories();

    // scrollController.addListener(refresh);
    dashboardController.fetchDashboardData();
    // languageController.fetchlanData(box.read("isoCode"));

    WidgetsBinding.instance.addPostFrameCallback((_) {});
  }

  final dashboardController = Get.find<DashboardController>();
  final countryListController = Get.find<CountryListController>();
  final historyController = Get.find<HistoryController>();
  final languagesController = Get.find<LanguagesController>();
  final sliderController = Get.find<SliderController>();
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
    await InAppUpdate.checkForUpdate()
        .then((info) {
          setState(() {
            if (info.updateAvailability == UpdateAvailability.updateAvailable) {
              print("update available");
              _update();
            }
          });
        })
        .catchError((error) {
          print(error.toString());
        });
  }

  void _update() async {
    print("Updating");
    await InAppUpdate.startFlexibleUpdate();
    InAppUpdate.completeFlexibleUpdate().then((_) {}).catchError((error) {
      print(error.toString());
    });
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
        // appBar: AppBar(
        //   scrolledUnderElevation: 0.0,
        //   surfaceTintColor: Colors.white,
        //   elevation: 0.0,
        //   // backgroundColor: const Color(0xff010E2A),
        //   backgroundColor: Colors.cyan,
        //   leading: GestureDetector(
        //     onTap: () {
        //       drawerController();
        //     },
        //     child: Icon(Icons.person, color: Colors.white),
        //   ),
        //   title: Row(
        //     children: [
        //       Obx(
        //         () => dashboardController.isLoading.value == false
        //             ? Text(
        //                 dashboardController
        //                     .alldashboardData
        //                     .value
        //                     .data!
        //                     .userInfo!
        //                     .resellerName
        //                     .toString(),
        //                 style: GoogleFonts.rubik(
        //                   color: Colors.white,
        //                   fontSize: 18,
        //                   fontWeight: FontWeight.w500,
        //                 ),
        //               )
        //             : SizedBox(),
        //       ),
        //       Spacer(),
        //     ],
        //   ),
        // ),
        body: Container(
          height: screenHeight,
          width: screenWidth,
          child: ListView(
            physics: BouncingScrollPhysics(),
            children: [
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
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: Container(
                        height: 60,
                        width: screenWidth,

                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Column(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    drawerController();
                                  },

                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Color(0xffF0B953),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(1),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Color(0xff010E2A),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(2.0),
                                          child: Icon(
                                            Icons.person,
                                            color: Color(0xffF0B953),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Obx(
                              () => dashboardController.isLoading.value == false
                                  ? Column(
                                      children: [
                                        Text(
                                          dashboardController
                                              .alldashboardData
                                              .value
                                              .data!
                                              .userInfo!
                                              .resellerName
                                              .toString(),
                                          style: GoogleFonts.rubik(
                                            color: Color(0xffF0B953),
                                            fontSize: 23,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          "${double.tryParse(dashboardController.alldashboardData.value.data!.balance.toString())!.toStringAsFixed(2)}",
                                          style: TextStyle(
                                            color: Color(0xffF0B953),
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    )
                                  : SizedBox(),
                            ),
                            Column(
                              children: [
                                Icon(Icons.notifications, color: Colors.white),
                              ],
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
                    // Find the country where the name is "Afghanistan"
                    var afghanistan = countryListController.finalCountryList
                        .firstWhere(
                          (country) => country['country_name'] == "Afghanistan",
                          orElse: () => null, // Return null if not found
                        );

                    if (afghanistan != null) {
                      print("The ID for Afghanistan is: ${afghanistan['id']}");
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
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      height: 50,
                      width: screenWidth,

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),

                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,

                          colors: [
                            Color(0xff0B2A66),
                            Color(0xff02153A),
                            Color(0xff04163E),
                          ],
                        ),

                        border: Border.all(
                          color: Colors.white.withOpacity(.10),
                          width: 1,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(.30),
                            blurRadius: 16,
                            spreadRadius: 1,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),

                      child: Stack(
                        children: [
                          /// TOP LIGHT EFFECT
                          Positioned(
                            top: -25,
                            left: -15,

                            child: Container(
                              height: 90,
                              width: 90,

                              decoration: BoxDecoration(
                                shape: BoxShape.circle,

                                color: Colors.white.withOpacity(.08),
                              ),
                            ),
                          ),

                          /// BOTTOM RIGHT LIGHT
                          Positioned(
                            bottom: -30,
                            right: -20,

                            child: Container(
                              height: 100,
                              width: 100,

                              decoration: BoxDecoration(
                                shape: BoxShape.circle,

                                color: Colors.blue.withOpacity(.10),
                              ),
                            ),
                          ),

                          /// SHINE OVERLAY
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),

                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,

                                colors: [
                                  Colors.white.withOpacity(.08),
                                  Colors.transparent,
                                  Colors.black.withOpacity(.08),
                                ],
                              ),
                            ),
                          ),

                          /// BUTTON CONTENT
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,

                              children: [
                                Container(
                                  height: 38,
                                  width: 38,

                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,

                                    color: Colors.white.withOpacity(.12),

                                    border: Border.all(
                                      color: Colors.white.withOpacity(.10),
                                    ),
                                  ),

                                  child: const Icon(
                                    Icons.flash_on_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Obx(
                                  () => Text(
                                    languagesController.tr("DIRECT_RECHARGE"),

                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 17,
                                      letterSpacing: .4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 5),
              Obx(
                () => categorisListController.isLoading.value == false
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),

                        child: GridView.builder(
                          shrinkWrap: true,

                          physics: const NeverScrollableScrollPhysics(),

                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,

                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,

                                childAspectRatio: .80,
                              ),

                          itemCount:
                              categorisListController.finalArrayCatList.length,

                          itemBuilder: (context, index) {
                            final data = categorisListController
                                .finalArrayCatList[index];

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

                                box.write("country_id", data["countryId"]);

                                box.write(
                                  "service_category_id",
                                  data["categoryId"],
                                );

                                box.write("catName", data["categoryName"]);

                                bundleController.initialpage = 1;

                                if (data["type"] == "social") {
                                  Get.toNamed(socialrechargescreen);
                                } else {
                                  box.write("catName", data["categoryName"]);

                                  box.write(
                                    "flagimageurl",
                                    data["countryImage"],
                                  );

                                  Get.toNamed(rechargescreen);
                                }
                              },

                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),

                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,

                                    colors: [
                                      Color(0xff0B2A66),
                                      Color(0xff04163E),
                                    ],
                                  ),

                                  border: Border.all(
                                    color: Colors.white.withOpacity(.08),
                                    width: 1,
                                  ),

                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(.20),

                                      blurRadius: 12,
                                      spreadRadius: 1,

                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),

                                child: Padding(
                                  padding: const EdgeInsets.all(10),

                                  child: Column(
                                    children: [
                                      /// TOP ICON
                                      Expanded(
                                        flex: 3,

                                        child: Center(
                                          child: Container(
                                            height: 50,
                                            width: 50,

                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(15),

                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.white.withOpacity(.08),

                                                  Colors.white.withOpacity(.03),
                                                ],
                                              ),

                                              border: Border.all(
                                                color: Colors.white.withOpacity(
                                                  .08,
                                                ),
                                              ),
                                            ),

                                            child: Padding(
                                              padding: const EdgeInsets.all(6),

                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(18),

                                                child:
                                                    data["type"] == "nonsocial"
                                                    ? Image.network(
                                                        data["countryImage"],

                                                        fit: BoxFit.cover,
                                                      )
                                                    : Image.asset(
                                                        imageList[index],

                                                        fit: BoxFit.contain,
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      /// TITLE
                                      Expanded(
                                        flex: 2,

                                        child: Center(
                                          child: Text(
                                            data["categoryName"],

                                            textAlign: TextAlign.center,

                                            maxLines: 2,

                                            overflow: TextOverflow.ellipsis,

                                            style: const TextStyle(
                                              color: Colors.white,

                                              fontSize: 10,

                                              fontWeight: FontWeight.w600,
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
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
              ),
              SizedBox(height: 10),
              Container(
                height: 100,
                width: screenWidth,

                child: Obx(() {
                  if (sliderController.isLoading.value) {
                    return const SizedBox();
                  }

                  final ads =
                      sliderController.allsliderlist.value.data!.advertisements;

                  final data = ads[currentSliderindex];

                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),

                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 12),
                      key: ValueKey(data.id), // unique key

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
                            color: Colors.blue.withOpacity(.22),
                            blurRadius: 14,
                            spreadRadius: 1,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(6),

                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),

                          child: Stack(
                            fit: StackFit.expand,

                            children: [
                              CachedNetworkImage(
                                imageUrl: data.adSliderImageUrl.toString(),
                                fit: BoxFit.fill,
                              ),

                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withOpacity(.35),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              // Container(
              //   height: 100,
              //   width: screenWidth,

              //   child: Obx(
              //     () => sliderController.isLoading.value == false
              //         ? CarouselSlider.builder(
              //             itemCount: sliderController
              //                 .allsliderlist
              //                 .value
              //                 .data!
              //                 .advertisements
              //                 .length,

              //             itemBuilder: (context, index, realIndex) {
              //               final data = sliderController
              //                   .allsliderlist
              //                   .value
              //                   .data!
              //                   .advertisements[index];

              //               return Container(
              //                 margin: const EdgeInsets.symmetric(
              //                   horizontal: 0,
              //                   vertical: 0,
              //                 ),

              //                 decoration: BoxDecoration(
              //                   borderRadius: BorderRadius.circular(28),

              //                   gradient: const LinearGradient(
              //                     begin: Alignment.topLeft,
              //                     end: Alignment.bottomRight,

              //                     colors: [
              //                       Color(0xff0B2A66),
              //                       Color(0xff04163E),
              //                     ],
              //                   ),

              //                   border: Border.all(
              //                     color: Colors.white.withOpacity(.08),
              //                     width: 1,
              //                   ),

              //                   boxShadow: [
              //                     BoxShadow(
              //                       color: Colors.blue.withOpacity(.22),
              //                       blurRadius: 14,
              //                       spreadRadius: 1,
              //                       offset: const Offset(0, 6),
              //                     ),
              //                   ],
              //                 ),

              //                 child: Padding(
              //                   padding: const EdgeInsets.all(6),

              //                   child: ClipRRect(
              //                     borderRadius: BorderRadius.circular(22),

              //                     child: Stack(
              //                       fit: StackFit.expand,

              //                       children: [
              //                         /// IMAGE
              //                         CachedNetworkImage(
              //                           imageUrl: data.adSliderImageUrl
              //                               .toString(),

              //                           fit: BoxFit.fill,

              //                           placeholder: (context, url) {
              //                             return const Center(
              //                               child: CircularProgressIndicator(
              //                                 color: Colors.white,
              //                                 strokeWidth: 1.5,
              //                               ),
              //                             );
              //                           },

              //                           errorWidget: (context, url, error) {
              //                             return const Center(
              //                               child: Icon(
              //                                 Icons.image_not_supported,
              //                                 color: Colors.white54,
              //                                 size: 30,
              //                               ),
              //                             );
              //                           },
              //                         ),

              //                         /// DARK OVERLAY
              //                         Container(
              //                           decoration: BoxDecoration(
              //                             gradient: LinearGradient(
              //                               begin: Alignment.bottomCenter,
              //                               end: Alignment.topCenter,

              //                               colors: [
              //                                 Colors.black.withOpacity(.35),
              //                                 Colors.transparent,
              //                               ],
              //                             ),
              //                           ),
              //                         ),

              //                         /// GLOW EFFECT
              //                         Positioned(
              //                           top: -20,
              //                           right: -20,

              //                           child: Container(
              //                             height: 80,
              //                             width: 80,

              //                             decoration: BoxDecoration(
              //                               shape: BoxShape.circle,

              //                               color: Colors.blue.withOpacity(.15),
              //                             ),
              //                           ),
              //                         ),
              //                       ],
              //                     ),
              //                   ),
              //                 ),
              //               );
              //             },

              //             options: CarouselOptions(
              //               height: 120,

              //               initialPage: 0,

              //               autoPlay: true,

              //               autoPlayInterval: const Duration(seconds: 3),

              //               autoPlayAnimationDuration: const Duration(
              //                 milliseconds: 800,
              //               ),

              //               enlargeCenterPage: true,

              //               viewportFraction: .88,
              //             ),
              //           )
              //         : const SizedBox(),
              //   ),
              // ),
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
                        ).format(double.parse(amount)),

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
        ).format(double.parse(amount)),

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

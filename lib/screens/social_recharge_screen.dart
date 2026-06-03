import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:watandaronline/controllers/bundles_controller.dart';
import 'package:watandaronline/controllers/language_controller.dart';
import 'package:watandaronline/controllers/service_controller.dart';
import 'package:watandaronline/helpers/language_helper.dart';
import 'package:watandaronline/helpers/price.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/widgets/number_textfield.dart';
import '../controllers/confirm_pin_controller.dart';
import '../global controller/languages_controller.dart';
import '../utils/colors.dart';

class SocialRechargeScreen extends StatefulWidget {
  SocialRechargeScreen({super.key});

  @override
  State<SocialRechargeScreen> createState() => _SocialRechargeScreenState();
}

class _SocialRechargeScreenState extends State<SocialRechargeScreen> {
  int selectedIndex = -1;
  int duration_selectedIndex = 0;

  List<Map<String, String>> duration = [];
  void initializeDuration() {
    duration = [
      {"Name": languagesController.tr("All"), "Value": ""},
      {"Name": languagesController.tr("UNLIMITED"), "Value": "unlimited"},
      {"Name": languagesController.tr("MONTHLY"), "Value": "monthly"},
      {"Name": languagesController.tr("WEEKLY"), "Value": "weekly"},
      {"Name": languagesController.tr("DAILY"), "Value": "daily"},
      {"Name": languagesController.tr("HOURLY"), "Value": "hourly"},
      {"Name": languagesController.tr("NIGHTLY"), "Value": "nightly"},
    ];
  }

  final box = GetStorage();
  final serviceController = Get.find<ServiceController>();
  final bundleController = Get.find<BundleController>();
  final confirmPinController = Get.find<ConfirmPinController>();
  final languagesController = Get.find<LanguagesController>();

  TextEditingController searchController = TextEditingController();

  final ScrollController scrollController = ScrollController();

  String search = "";

  @override
  void initState() {
    super.initState();
    bundleController.finalList.clear();
    bundleController.initialpage = 1;

    initializeDuration();
    bundleController.fetchallbundles();
    scrollController.addListener(refresh);
    // Use addPostFrameCallback to ensure this runs after the initial build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      serviceController.fetchservices();
    });
  }

  Future<void> refresh() async {
    final int totalPages =
        bundleController.allbundleslist.value.payload?.pagination!.totalPages ??
        0;
    final int currentPage = bundleController.initialpage;

    // Prevent loading more pages if we've reached the last page
    if (currentPage >= totalPages) {
      print(
        "End..........................................End.....................",
      );
      return;
    }

    // Check if the scroll position is at the bottom
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      bundleController.initialpage++;

      // Prevent fetching if the next page exceeds total pages
      if (bundleController.initialpage <= totalPages) {
        print("Load More...................");
        bundleController.fetchallbundles();
      } else {
        bundleController.initialpage =
            totalPages; // Reset to the last valid page
        print("Already on the last page");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        confirmPinController.numberController.clear();
        return true;
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: const Color(0xff02153A),
          appBar: AppBar(
            leading: GestureDetector(
              onTap: () {
                confirmPinController.numberController.clear();

                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back, color: Colors.white),
            ),
            backgroundColor: const Color(0xff02153A),
            elevation: 0.0,
            centerTitle: true,
            title: GestureDetector(
              onTap: () {
                print(box.read("permission"));
              },

              child: Text(
                box.read("catName").toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              height: screenHeight,
              width: screenWidth,
              child: Column(
                children: [
                  Container(
                    height: 55,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Color(0xff0A245F),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.10),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: confirmPinController.numberController,
                          maxLength: 200,

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                          decoration: InputDecoration(
                            counterText: "",
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: languagesController.tr(
                              "ENTER_ID_OR_NUMBER",
                            ),

                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.35),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 7),
                  Container(
                    height: 70,
                    color: Colors.transparent,
                    width: MediaQuery.of(context).size.width,

                    child: Obx(() {
                      final services =
                          serviceController
                              .allserviceslist
                              .value
                              .data
                              ?.services ??
                          [];

                      final filteredServices =
                          confirmPinController.numberController.text.isEmpty
                          ? services
                          : services.where((service) {
                              return service.company?.companycodes?.any((code) {
                                    final reservedDigit =
                                        code.reservedDigit ?? '';

                                    return confirmPinController
                                        .numberController
                                        .text
                                        .startsWith(reservedDigit);
                                  }) ??
                                  false;
                            }).toList();

                      final displayServices = filteredServices.isEmpty
                          ? services
                          : filteredServices;

                      if (serviceController.isLoading.value) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1.2,
                          ),
                        );
                      }

                      return ListView.separated(
                        physics: const BouncingScrollPhysics(),

                        scrollDirection: Axis.horizontal,

                        separatorBuilder: (_, __) => const SizedBox(width: 10),

                        itemCount: displayServices.length,

                        itemBuilder: (context, index) {
                          final data = displayServices[index];

                          return GestureDetector(
                            onTap: () {
                              bundleController.initialpage = 1;
                              bundleController.finalList.clear();

                              box.write("company_id", data.companyId);

                              bundleController.fetchallbundles();
                            },

                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),

                              width: 90,

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),

                                border: Border.all(
                                  color: Colors.white.withOpacity(.10),
                                ),
                                color: Color(0xff0A245F),
                              ),

                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,

                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),

                                      color: Colors.white.withOpacity(.08),

                                      border: Border.all(
                                        color: Colors.white.withOpacity(.12),
                                      ),
                                    ),

                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),

                                      child: CachedNetworkImage(
                                        imageUrl:
                                            data.company?.companyLogo ?? '',
                                        fit: BoxFit.contain,

                                        placeholder: (context, url) {
                                          return const Center(
                                            child: SizedBox(
                                              height: 14,
                                              width: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.5,
                                                color: Colors.white,
                                              ),
                                            ),
                                          );
                                        },

                                        errorWidget: (context, url, error) {
                                          return const Icon(
                                            Icons.image_not_supported_outlined,
                                            color: Colors.white54,
                                            size: 18,
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      data.company?.companyName ?? "",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,

                                      style: TextStyle(
                                        color: Colors.white.withOpacity(.75),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),

                  SizedBox(height: 7),
                  Container(
                    width: screenWidth,
                    height: 42,
                    color: Colors.transparent,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      scrollDirection: Axis.horizontal,
                      separatorBuilder: (context, index) {
                        return Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            height: 20,
                            width: 1.2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withOpacity(.25),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      itemCount: duration.length,
                      itemBuilder: (context, index) {
                        final isSelected = duration_selectedIndex == index;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              duration_selectedIndex = index;

                              box.write(
                                "validity_type",
                                duration[index]["Value"],
                              );

                              bundleController.initialpage = 1;
                              bundleController.finalList.clear();
                              bundleController.fetchallbundles();
                            });
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                duration[index]["Name"]!,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected
                                      ? const Color(0xffF5B82E)
                                      : Colors.white.withOpacity(.65),
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 6),

                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 3,
                                width: isSelected ? 28 : 0,
                                decoration: BoxDecoration(
                                  color: const Color(0xffF5B82E),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: const Color(
                                              0xffF5B82E,
                                            ).withOpacity(.45),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : [],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 7),
                  Container(
                    height: 55,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xff0A245F),
                      border: Border.all(
                        color: Colors.white.withOpacity(.10),
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      onChanged: (value) {
                        bundleController.finalList.clear();
                        bundleController.initialpage = 1;

                        box.write("search_tag", value.toString());

                        bundleController.fetchallbundles();

                        print(value.toString());
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 17,
                        ),
                        hintText: languagesController.tr("SEARCH"),
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(.35),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 12, right: 8),
                          child: Icon(
                            Icons.search,
                            color: Colors.white.withOpacity(.40),
                            size: 21,
                          ),
                        ),
                        suffixIcon: GestureDetector(
                          onTap: () {
                            // optional filter action
                          },
                          child: Container(
                            width: 44,
                            height: 44,
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white.withOpacity(.06),
                              border: Border.all(
                                color: Colors.white.withOpacity(.10),
                              ),
                            ),
                            child: Icon(
                              Icons.tune,
                              color: Colors.white.withOpacity(.65),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 7),
                  Obx(
                    () => bundleController.isLoading.value == false
                        ? Container(
                            child:
                                bundleController
                                    .allbundleslist
                                    .value
                                    .data!
                                    .bundles!
                                    .isNotEmpty
                                ? SizedBox()
                                : Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          "assets/icons/empty.png",
                                          height: 80,
                                        ),
                                        Text(
                                          languagesController.tr(
                                            "NO_DATA_FOUND",
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          )
                        : SizedBox(),
                  ),

                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(0.0),
                      child: Obx(
                        () => bundleController.isLoading.value == false
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: GridView.builder(
                                  shrinkWrap: false,
                                  physics: AlwaysScrollableScrollPhysics(),
                                  controller: scrollController,
                                  itemCount: bundleController.finalList.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 8.0,
                                        mainAxisSpacing: 7.0,
                                        childAspectRatio: 0.45,
                                      ),
                                  itemBuilder: (context, index) {
                                    final data =
                                        bundleController.finalList[index];
                                    return GestureDetector(
                                      onTap: () {
                                        if (confirmPinController
                                            .numberController
                                            .text
                                            .isEmpty) {
                                          Fluttertoast.showToast(
                                            msg: languagesController.tr(
                                              "ENTER_NUMBER_OR_ID",
                                            ),
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.black,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                        } else {
                                          box.write(
                                            "bundleID",
                                            data.id.toString(),
                                          );
                                          Get.toNamed(confirmpinscreen);
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          color: const Color(0xff0A245F),
                                          border: Border.all(
                                            color: Colors.blueAccent
                                                .withOpacity(.30),
                                            width: 1,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    8,
                                                    8,
                                                    8,
                                                    2,
                                                  ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 7,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white
                                                          .withOpacity(.07),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      border: Border.all(
                                                        color: Colors.white
                                                            .withOpacity(.12),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      data
                                                          .service!
                                                          .company!
                                                          .companyName
                                                          .toString(),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color: Colors.white
                                                            .withOpacity(.60),
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),

                                                  const Spacer(),

                                                  Container(
                                                    height: 34,
                                                    width: 34,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color: Colors.blueAccent
                                                            .withOpacity(.35),
                                                        width: 1,
                                                      ),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            3,
                                                          ),
                                                      child: CircleAvatar(
                                                        backgroundColor: Colors
                                                            .white
                                                            .withOpacity(.06),
                                                        backgroundImage:
                                                            NetworkImage(
                                                              data
                                                                  .service!
                                                                  .company!
                                                                  .companyLogo
                                                                  .toString(),
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                      8,
                                                      4,
                                                      8,
                                                      8,
                                                    ),
                                                child: Column(
                                                  children: [
                                                    Container(
                                                      height: 68,
                                                      width: 68,
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xff02153A,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              14,
                                                            ),
                                                        border: Border.all(
                                                          color: Colors
                                                              .blueAccent
                                                              .withOpacity(.40),
                                                          width: 1.3,
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.blue
                                                                .withOpacity(
                                                                  .18,
                                                                ),
                                                            blurRadius: 12,
                                                            spreadRadius: 1,
                                                          ),
                                                        ],
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              9,
                                                            ),
                                                        child: Image.network(
                                                          data
                                                              .service!
                                                              .company!
                                                              .companyLogo
                                                              .toString(),
                                                          fit: BoxFit.contain,
                                                        ),
                                                      ),
                                                    ),

                                                    const SizedBox(height: 6),

                                                    Text(
                                                      data.bundleTitle
                                                          .toString(),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        height: 1.4,
                                                      ),
                                                    ),

                                                    const SizedBox(height: 5),

                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        PriceTextView(
                                                          price: data
                                                              .sellingPrice
                                                              .toString(),
                                                          color: const Color(
                                                            0xffF4C542,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 3,
                                                        ),
                                                        Text(
                                                          box
                                                              .read(
                                                                "currency_code",
                                                              )
                                                              .toString(),
                                                          style:
                                                              const TextStyle(
                                                                color: Color(
                                                                  0xffF4C542,
                                                                ),
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                              ),
                                                        ),
                                                      ],
                                                    ),

                                                    const SizedBox(height: 5),

                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 3,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white
                                                            .withOpacity(.05),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                        border: Border.all(
                                                          color: Colors.white
                                                              .withOpacity(.10),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        data.validityType
                                                                    .toString() ==
                                                                "unlimited"
                                                            ? languagesController
                                                                  .tr(
                                                                    "UNLIMITED",
                                                                  )
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "monthly"
                                                            ? languagesController
                                                                  .tr("MONTHLY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "weekly"
                                                            ? languagesController
                                                                  .tr("WEEKLY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "daily"
                                                            ? languagesController
                                                                  .tr("DAILY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "hourly"
                                                            ? languagesController
                                                                  .tr("HOURLY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "nightly"
                                                            ? languagesController
                                                                  .tr("NIGHTLY")
                                                            : "",
                                                        style: TextStyle(
                                                          color: Colors.white
                                                              .withOpacity(.60),
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),

                                                    const Spacer(),

                                                    Container(
                                                      height: 1,
                                                      width: double.infinity,
                                                      color: Colors.white
                                                          .withOpacity(.07),
                                                    ),

                                                    const SizedBox(height: 5),

                                                    Text(
                                                      languagesController.tr(
                                                        "BUY",
                                                      ),
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xffF4C542,
                                                        ),
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),

                                                    const SizedBox(height: 1),

                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        SPriceTextView(
                                                          price: data
                                                              .buyingPrice
                                                              .toString(),
                                                          color: Colors.white54,
                                                        ),
                                                        const SizedBox(
                                                          width: 3,
                                                        ),
                                                        Text(
                                                          box
                                                              .read(
                                                                "currency_code",
                                                              )
                                                              .toString(),
                                                          style:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white54,
                                                                fontSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: GridView.builder(
                                  shrinkWrap: false,
                                  physics: AlwaysScrollableScrollPhysics(),
                                  controller: scrollController,
                                  itemCount: bundleController.finalList.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 8.0,
                                        mainAxisSpacing: 7.0,
                                        childAspectRatio: 0.45,
                                      ),
                                  itemBuilder: (context, index) {
                                    final data =
                                        bundleController.finalList[index];
                                    return GestureDetector(
                                      onTap: () {
                                        if (confirmPinController
                                            .numberController
                                            .text
                                            .isEmpty) {
                                          Fluttertoast.showToast(
                                            msg: languagesController.tr(
                                              "ENTER_NUMBER_OR_ID",
                                            ),
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.black,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                        } else {
                                          box.write(
                                            "bundleID",
                                            data.id.toString(),
                                          );
                                          Get.toNamed(confirmpinscreen);
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            24,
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
                                            width: 1,
                                          ),

                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.blue.withOpacity(
                                                .22,
                                              ),
                                              blurRadius: 14,
                                              spreadRadius: 1,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),

                                        child: Column(
                                          children: [
                                            /// TOP HEADER
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 10,
                                                  ),

                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    const BorderRadius.only(
                                                      topLeft: Radius.circular(
                                                        24,
                                                      ),
                                                      topRight: Radius.circular(
                                                        24,
                                                      ),
                                                    ),

                                                color: Colors.white.withOpacity(
                                                  .05,
                                                ),

                                                border: Border(
                                                  bottom: BorderSide(
                                                    color: Colors.white
                                                        .withOpacity(.06),
                                                  ),
                                                ),
                                              ),

                                              child: Row(
                                                children: [
                                                  /// COMPANY NAME
                                                  Expanded(
                                                    child: Text(
                                                      data
                                                          .service!
                                                          .company!
                                                          .companyName
                                                          .toString(),

                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,

                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),

                                                  const SizedBox(width: 8),

                                                  /// SMALL LOGO
                                                  Container(
                                                    height: 28,
                                                    width: 28,

                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),

                                                      gradient: LinearGradient(
                                                        colors: [
                                                          Colors.white
                                                              .withOpacity(.10),
                                                          Colors.white
                                                              .withOpacity(.03),
                                                        ],
                                                      ),

                                                      border: Border.all(
                                                        color: Colors.white
                                                            .withOpacity(.08),
                                                      ),
                                                    ),

                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),

                                                      child: Image.network(
                                                        data
                                                            .service!
                                                            .company!
                                                            .companyLogo
                                                            .toString(),
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            /// BODY
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),

                                                child: Column(
                                                  children: [
                                                    /// MAIN IMAGE
                                                    Container(
                                                      height: 60,
                                                      width: 60,

                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              15,
                                                            ),

                                                        gradient: LinearGradient(
                                                          colors: [
                                                            Colors.white
                                                                .withOpacity(
                                                                  .08,
                                                                ),
                                                            Colors.white
                                                                .withOpacity(
                                                                  .03,
                                                                ),
                                                          ],
                                                        ),

                                                        border: Border.all(
                                                          color: Colors.white
                                                              .withOpacity(.08),
                                                        ),
                                                      ),

                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              6,
                                                            ),

                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                16,
                                                              ),

                                                          child: Image.network(
                                                            data
                                                                .service!
                                                                .company!
                                                                .companyLogo
                                                                .toString(),
                                                            fit: BoxFit.cover,
                                                          ),
                                                        ),
                                                      ),
                                                    ),

                                                    const SizedBox(height: 5),

                                                    /// TITLE
                                                    Text(
                                                      data.bundleTitle
                                                          .toString(),

                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,

                                                      textAlign:
                                                          TextAlign.center,

                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),

                                                    const SizedBox(height: 10),

                                                    /// SELL PRICE
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,

                                                      children: [
                                                        PriceTextView(
                                                          price: data
                                                              .sellingPrice
                                                              .toString(),
                                                          color: Colors.white,
                                                        ),

                                                        const SizedBox(
                                                          width: 3,
                                                        ),

                                                        Text(
                                                          box
                                                              .read(
                                                                "currency_code",
                                                              )
                                                              .toString(),

                                                          style: TextStyle(
                                                            color:
                                                                Colors.white70,
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                      ],
                                                    ),

                                                    const SizedBox(height: 5),

                                                    /// VALIDITY
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 14,
                                                            vertical: 6,
                                                          ),

                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              14,
                                                            ),

                                                        gradient:
                                                            const LinearGradient(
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

                                                      child: Text(
                                                        data.validityType
                                                                    .toString() ==
                                                                "unlimited"
                                                            ? languagesController
                                                                  .tr(
                                                                    "UNLIMITED",
                                                                  )
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "monthly"
                                                            ? languagesController
                                                                  .tr("MONTHLY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "weekly"
                                                            ? languagesController
                                                                  .tr("WEEKLY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "daily"
                                                            ? languagesController
                                                                  .tr("DAILY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "hourly"
                                                            ? languagesController
                                                                  .tr("HOURLY")
                                                            : data.validityType
                                                                      .toString() ==
                                                                  "nightly"
                                                            ? languagesController
                                                                  .tr("NIGHTLY")
                                                            : "",

                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),

                                                    /// BUY SECTION
                                                    SizedBox(height: 5),
                                                    Column(
                                                      children: [
                                                        Text(
                                                          languagesController
                                                              .tr("BUY"),

                                                          style: TextStyle(
                                                            color: Colors
                                                                .amber
                                                                .shade300,
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),

                                                        const SizedBox(
                                                          height: 4,
                                                        ),

                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,

                                                          children: [
                                                            SPriceTextView(
                                                              price: data
                                                                  .buyingPrice
                                                                  .toString(),
                                                              color: Colors
                                                                  .amber
                                                                  .shade300,
                                                            ),

                                                            const SizedBox(
                                                              width: 3,
                                                            ),

                                                            Text(
                                                              box
                                                                  .read(
                                                                    "currency_code",
                                                                  )
                                                                  .toString(),

                                                              style: TextStyle(
                                                                color: Colors
                                                                    .amber
                                                                    .shade300,
                                                                fontSize: 11,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ),
                  ),
                  Obx(
                    () => bundleController.isLoading.value == true
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                color: AppColors.defaultColor,
                              ),
                            ],
                          )
                        : SizedBox(),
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

class NewPasteRestrictionFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Check if the new value contains any non-digit characters
    if (!RegExp(r'^\d*$').hasMatch(newValue.text)) {
      // Show an error if the input is not numeric
      Get.snackbar(
        "Error",
        "Only allow English number format",
        colorText: Colors.white,
        duration: Duration(milliseconds: 1000),
        backgroundColor: Colors.black,
      );
      return oldValue; // Block the update
    }

    return newValue; // Allow the update if the input is numeric
  }
}

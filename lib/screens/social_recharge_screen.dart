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
                    height: 60,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        colors: [Color(0xff0B2A66), Color(0xff061B49)],
                      ),
                      border: Border.all(
                        color: Colors.blueAccent.withOpacity(.4),
                        width: 1,
                      ),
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
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        controller: confirmPinController.numberController,
                        maxLength: 200,
                        style: TextStyle(color: Colors.white, fontSize: 16),
                        decoration: InputDecoration(
                          counterText: "",
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 20,
                            horizontal: 12,
                          ),
                          hintText: languagesController.tr(
                            "ENTER_ID_OR_NUMBER",
                          ),
                          hintStyle: TextStyle(
                            color: Colors.white54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 7),
                  Container(
                    height: 65,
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
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,

                        separatorBuilder: (context, index) {
                          return const SizedBox(width: 12);
                        },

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

                            child: Padding(
                              padding: const EdgeInsets.all(4),

                              child: Container(
                                height: 60,
                                width: 60,

                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),

                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,

                                    colors: [
                                      Color(0xff103B8C),
                                      Color(0xff04163E),
                                    ],
                                  ),

                                  border: Border.all(
                                    color: Colors.white.withOpacity(.12),
                                    width: 1.2,
                                  ),

                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(.22),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),

                                /// INNER IMAGE CONTAINER
                                child: Center(
                                  child: Container(
                                    height: 55,
                                    width: 55,

                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),

                                      color: Colors.white.withOpacity(.04),

                                      border: Border.all(
                                        color: Colors.white.withOpacity(.08),
                                      ),
                                    ),

                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(15),

                                      child: CachedNetworkImage(
                                        imageUrl:
                                            data.company?.companyLogo ?? '',

                                        fit: BoxFit.fill,

                                        placeholder: (context, url) {
                                          return const Center(
                                            child: SizedBox(
                                              height: 16,
                                              width: 16,

                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 1.3,
                                              ),
                                            ),
                                          );
                                        },

                                        errorWidget: (context, url, error) {
                                          return const Icon(
                                            Icons.image_not_supported,
                                            color: Colors.white54,
                                            size: 20,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                  SizedBox(height: 10),
                  Container(
                    width: screenWidth,
                    height: 55,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),

                      gradient: LinearGradient(
                        colors: [Color(0xff0B2A66), Color(0xff04163E)],
                      ),

                      border: Border.all(color: Colors.white.withOpacity(.08)),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(.18),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),

                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 10),

                      separatorBuilder: (context, index) {
                        return const SizedBox(width: 8);
                      },

                      scrollDirection: Axis.horizontal,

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

                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),

                            margin: const EdgeInsets.symmetric(vertical: 7),

                            padding: const EdgeInsets.symmetric(horizontal: 18),

                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),

                              gradient: isSelected
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xff1E5EFF),
                                        Color(0xff0A2F7A),
                                      ],
                                    )
                                  : null,

                              color: isSelected
                                  ? null
                                  : Colors.white.withOpacity(.04),

                              border: Border.all(
                                color: isSelected
                                    ? Colors.white.withOpacity(.20)
                                    : Colors.white.withOpacity(.06),
                              ),

                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(.30),
                                        blurRadius: 10,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),

                            child: Center(
                              child: Text(
                                duration[index]["Name"]!,

                                style: TextStyle(
                                  fontSize: 14,

                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white70,

                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    height: 58,
                    width: screenWidth,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),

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
                          blurRadius: 12,
                          spreadRadius: 1,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),

                    child: TextField(
                      style: const TextStyle(color: Colors.white, fontSize: 15),

                      onChanged: (value) {
                        bundleController.finalList.clear();

                        bundleController.initialpage = 1;

                        box.write("search_tag", value.toString());

                        bundleController.fetchallbundles();

                        print(value.toString());
                      },

                      decoration: InputDecoration(
                        border: InputBorder.none,

                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 17,
                        ),

                        hintText: languagesController.tr("SEARCH"),

                        hintStyle: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),

                        prefixIcon: Container(
                          margin: const EdgeInsets.all(10),

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(.08),
                          ),

                          child: const Icon(
                            Icons.search,
                            color: Colors.white70,
                            size: 22,
                          ),
                        ),

                        suffixIcon: GestureDetector(
                          onTap: () {
                            // optional search action
                          },

                          child: Container(
                            margin: const EdgeInsets.all(10),

                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),

                              gradient: const LinearGradient(
                                colors: [Color(0xff1E5EFF), Color(0xff0A2F7A)],
                              ),
                            ),

                            child: const Icon(
                              Icons.tune,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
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

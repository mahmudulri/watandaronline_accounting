import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:watandaronline/controllers/bundles_controller.dart';
import 'package:watandaronline/controllers/service_controller.dart';
import 'package:watandaronline/helpers/price.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/widgets/number_textfield.dart';
import '../controllers/confirm_pin_controller.dart';
import '../global controller/languages_controller.dart';
import '../utils/colors.dart';

class RechargeScreen extends StatefulWidget {
  RechargeScreen({super.key, this.flagimageurl});

  String? flagimageurl;

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  int selectedIndex = -1;
  int duration_selectedIndex = 0;

  final languagesController = Get.find<LanguagesController>();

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

  TextEditingController searchController = TextEditingController();

  final ScrollController scrollController = ScrollController();

  String search = "";

  @override
  void initState() {
    super.initState();
    initializeDuration();
    bundleController.finalList.clear();
    bundleController.initialpage = 1;

    confirmPinController.numberController.addListener(oncleared);

    bundleController.fetchallbundles();
    scrollController.addListener(refresh);
    // Use addPostFrameCallback to ensure this runs after the initial build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      serviceController.fetchservices();
    });
  }

  void oncleared() {
    if (confirmPinController.numberController.text.isEmpty) {
      setState(() {});
    } else {}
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
            title: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Visibility(
                  visible: true,
                  child: Container(
                    height: 25,
                    width: 45,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      image: DecorationImage(
                        image: NetworkImage(
                          box.read("flagimageurl").toString(),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  box.read("catName").toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              height: screenHeight,
              width: screenWidth,
              child: Column(
                children: [
                  CustomTextField(
                    confirmPinController: confirmPinController.numberController,
                    languageData: languagesController.tr("ENTER_YOUR_NUMBER"),
                  ),
                  SizedBox(height: 10),
                  Container(
                    height: 65,
                    color: Colors.transparent,
                    width: MediaQuery.of(context).size.width,

                    child: Obx(() {
                      /// GET SERVICES
                      final services =
                          serviceController
                              .allserviceslist
                              .value
                              .data
                              ?.services ??
                          [];

                      /// FILTER SERVICES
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

                      /// DISPLAY SERVICES
                      final displayServices = filteredServices.isEmpty
                          ? services
                          : filteredServices;

                      /// LOADING
                      if (serviceController.isLoading.value) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1.2,
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 10),

                        shrinkWrap: true,

                        scrollDirection: Axis.horizontal,

                        separatorBuilder: (context, index) {
                          return const SizedBox(width: 10);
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

                            child: Container(
                              height: 68,
                              width: 68,

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),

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
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),

                              child: Center(
                                child: Container(
                                  height: 58,
                                  width: 58,

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),

                                    color: Colors.white.withOpacity(.04),

                                    border: Border.all(
                                      color: Colors.white.withOpacity(.08),
                                    ),
                                  ),

                                  child: Padding(
                                    padding: const EdgeInsets.all(5),

                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),

                                      child: CachedNetworkImage(
                                        imageUrl:
                                            data.company?.companyLogo ?? '',

                                        fit: BoxFit.fill,

                                        placeholder: (context, url) {
                                          return const Center(
                                            child: SizedBox(
                                              height: 18,
                                              width: 18,

                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 1.5,
                                              ),
                                            ),
                                          );
                                        },

                                        errorWidget: (context, url, error) {
                                          return const Icon(
                                            Icons.image_not_supported,
                                            color: Colors.white54,
                                            size: 22,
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
                    height: 58,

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

                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: ListView.separated(
                        physics: BouncingScrollPhysics(),
                        scrollDirection: Axis.horizontal,

                        separatorBuilder: (context, index) {
                          return const SizedBox(width: 8);
                        },

                        itemCount: duration.length,

                        itemBuilder: (context, index) {
                          final bool isSelected =
                              duration_selectedIndex == index;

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

                              margin: const EdgeInsets.symmetric(vertical: 8),

                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),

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
                                      ? Colors.white.withOpacity(.14)
                                      : Colors.white.withOpacity(.05),
                                ),

                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: Colors.blue.withOpacity(.28),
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
                                    fontSize: 13,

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
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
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

                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 17,
                        ),

                        hintText: languagesController.tr("SEARCH"),

                        hintStyle: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),

                        /// LEFT SEARCH ICON
                        prefixIcon: Container(
                          margin: const EdgeInsets.all(10),

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(.08),
                          ),

                          child: const Icon(
                            Icons.search_rounded,
                            color: Colors.white70,
                            size: 22,
                          ),
                        ),

                        /// RIGHT BUTTON
                        suffixIcon: GestureDetector(
                          onTap: () {
                            // optional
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
                              Icons.tune_rounded,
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
                    child: Obx(
                      () =>
                          bundleController.isLoading.value == false &&
                              bundleController.finalList.isNotEmpty
                          ? RefreshIndicator(
                              onRefresh: refresh,
                              child: ListView.separated(
                                shrinkWrap: false,
                                physics: AlwaysScrollableScrollPhysics(),
                                controller: scrollController,
                                separatorBuilder: (context, index) {
                                  return SizedBox(height: 5);
                                },
                                itemCount: bundleController.finalList.length,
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
                                            "ENTER_YOUR_NUMBER",
                                          ),
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor: Colors.black,
                                          textColor: Colors.white,
                                          fontSize: 16.0,
                                        );
                                      } else {
                                        if (box.read("permission") == "no" ||
                                            confirmPinController
                                                    .numberController
                                                    .text
                                                    .length
                                                    .toString() !=
                                                box
                                                    .read("maxlength")
                                                    .toString()) {
                                          Fluttertoast.showToast(
                                            msg: languagesController.tr(
                                              "ENTER_A_CORRECT_NUMBER",
                                            ),
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.black,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                          // Stop further execution if permission is "no"
                                        } else {
                                          box.write(
                                            "bundleID",
                                            data.id.toString(),
                                          );

                                          Get.toNamed(confirmpinscreen);
                                        }
                                      }
                                    },
                                    child: Container(
                                      width: screenWidth,

                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(22),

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
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),

                                        child: Row(
                                          children: [
                                            /// LEFT IMAGE
                                            Container(
                                              height: 62,
                                              width: 62,

                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(18),

                                                gradient: LinearGradient(
                                                  colors: [
                                                    Colors.white.withOpacity(
                                                      .08,
                                                    ),
                                                    Colors.white.withOpacity(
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
                                                padding: const EdgeInsets.all(
                                                  5,
                                                ),

                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(14),

                                                  child: Image.network(
                                                    data
                                                        .service!
                                                        .company!
                                                        .companyLogo
                                                        .toString(),

                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(width: 8),

                                            /// TITLE + VALIDITY
                                            Expanded(
                                              flex: 3,

                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,

                                                children: [
                                                  Text(
                                                    data.bundleTitle.toString(),

                                                    maxLines: 4,
                                                    overflow:
                                                        TextOverflow.ellipsis,

                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),

                                                  const SizedBox(height: 8),

                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 5,
                                                        ),

                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14,
                                                          ),

                                                      gradient:
                                                          const LinearGradient(
                                                            colors: [
                                                              Color(0xff1E5EFF),
                                                              Color(0xff0A2F7A),
                                                            ],
                                                          ),
                                                    ),

                                                    child: Text(
                                                      data.validityType
                                                                  .toString() ==
                                                              "unlimited"
                                                          ? languagesController
                                                                .tr("UNLIMITED")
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
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            /// SELL PRICE
                                            Expanded(
                                              flex: 2,

                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,

                                                children: [
                                                  Text(
                                                    languagesController.tr(
                                                      "SELL",
                                                    ),

                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),

                                                  const SizedBox(height: 5),

                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,

                                                    children: [
                                                      PriceTextView(
                                                        price: data.sellingPrice
                                                            .toString(),
                                                        color: Colors.white,
                                                      ),

                                                      const SizedBox(width: 3),

                                                      Text(
                                                        box
                                                            .read(
                                                              "currency_code",
                                                            )
                                                            .toString(),

                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),

                                            /// BUY PRICE
                                            Expanded(
                                              flex: 2,

                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,

                                                children: [
                                                  Text(
                                                    languagesController.tr(
                                                      "BUY",
                                                    ),

                                                    style: TextStyle(
                                                      color:
                                                          Colors.amber.shade300,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),

                                                  const SizedBox(height: 5),

                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,

                                                    children: [
                                                      Text(
                                                        NumberFormat.currency(
                                                          locale: 'en_US',
                                                          symbol: '',
                                                          decimalDigits: 2,
                                                        ).format(
                                                          double.parse(
                                                            data.buyingPrice
                                                                .toString(),
                                                          ),
                                                        ),

                                                        style: TextStyle(
                                                          color: Colors
                                                              .amber
                                                              .shade300,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),

                                                      const SizedBox(width: 2),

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
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w500,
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
                                    ),
                                  );
                                },
                              ),
                            )
                          : bundleController.finalList.isEmpty
                          ? SizedBox()
                          : RefreshIndicator(
                              onRefresh: refresh,
                              child: ListView.separated(
                                shrinkWrap: false,
                                physics: AlwaysScrollableScrollPhysics(),
                                controller: scrollController,
                                separatorBuilder: (context, index) {
                                  return SizedBox(height: 5);
                                },
                                itemCount: bundleController.finalList.length,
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
                                            "ENTER_YOUR_NUMBER",
                                          ),
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor: Colors.black,
                                          textColor: Colors.white,
                                          fontSize: 16.0,
                                        );
                                      } else {
                                        if (box.read("permission") == "no" ||
                                            confirmPinController
                                                    .numberController
                                                    .text
                                                    .length
                                                    .toString() !=
                                                box
                                                    .read("maxlength")
                                                    .toString()) {
                                          Fluttertoast.showToast(
                                            msg: languagesController.tr(
                                              "ENTER_A_CORRECT_NUMBER",
                                            ),
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.black,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                          // Stop further execution if permission is "no"
                                        } else {
                                          box.write(
                                            "bundleID",
                                            data.id.toString(),
                                          );

                                          Get.toNamed(confirmpinscreen);
                                        }
                                      }
                                    },
                                    child: Container(
                                      width: screenWidth,

                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(22),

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
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),

                                        child: Row(
                                          children: [
                                            /// LEFT IMAGE
                                            Container(
                                              height: 62,
                                              width: 62,

                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(18),

                                                gradient: LinearGradient(
                                                  colors: [
                                                    Colors.white.withOpacity(
                                                      .08,
                                                    ),
                                                    Colors.white.withOpacity(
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
                                                padding: const EdgeInsets.all(
                                                  5,
                                                ),

                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(14),

                                                  child: Image.network(
                                                    data
                                                        .service!
                                                        .company!
                                                        .companyLogo
                                                        .toString(),

                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(width: 8),

                                            /// TITLE + VALIDITY
                                            Expanded(
                                              flex: 3,

                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,

                                                children: [
                                                  Text(
                                                    data.bundleTitle.toString(),

                                                    maxLines: 4,
                                                    overflow:
                                                        TextOverflow.ellipsis,

                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),

                                                  const SizedBox(height: 8),

                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 5,
                                                        ),

                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14,
                                                          ),

                                                      gradient:
                                                          const LinearGradient(
                                                            colors: [
                                                              Color(0xff1E5EFF),
                                                              Color(0xff0A2F7A),
                                                            ],
                                                          ),
                                                    ),

                                                    child: Text(
                                                      data.validityType
                                                                  .toString() ==
                                                              "unlimited"
                                                          ? languagesController
                                                                .tr("UNLIMITED")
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
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            /// SELL PRICE
                                            Expanded(
                                              flex: 2,

                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,

                                                children: [
                                                  Text(
                                                    languagesController.tr(
                                                      "SELL",
                                                    ),

                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),

                                                  const SizedBox(height: 5),

                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,

                                                    children: [
                                                      PriceTextView(
                                                        price: data.sellingPrice
                                                            .toString(),
                                                        color: Colors.white,
                                                      ),

                                                      const SizedBox(width: 3),

                                                      Text(
                                                        box
                                                            .read(
                                                              "currency_code",
                                                            )
                                                            .toString(),

                                                        style: const TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),

                                            /// BUY PRICE
                                            Expanded(
                                              flex: 2,

                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,

                                                children: [
                                                  Text(
                                                    languagesController.tr(
                                                      "BUY",
                                                    ),

                                                    style: TextStyle(
                                                      color:
                                                          Colors.amber.shade300,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),

                                                  const SizedBox(height: 5),

                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,

                                                    children: [
                                                      Text(
                                                        NumberFormat.currency(
                                                          locale: 'en_US',
                                                          symbol: '',
                                                          decimalDigits: 2,
                                                        ).format(
                                                          double.parse(
                                                            data.buyingPrice
                                                                .toString(),
                                                          ),
                                                        ),

                                                        style: TextStyle(
                                                          color: Colors
                                                              .amber
                                                              .shade300,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),

                                                      const SizedBox(width: 2),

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
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w500,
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
                                    ),
                                  );
                                },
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

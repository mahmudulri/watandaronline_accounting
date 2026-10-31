import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:watandaronline/controllers/dashboard_controller.dart';
import 'package:watandaronline/controllers/history_controller.dart';
import 'package:watandaronline/controllers/language_controller.dart';
import 'package:watandaronline/controllers/order_list_controller.dart';
import 'package:watandaronline/controllers/time_zone_controller.dart';
import 'package:watandaronline/screens/order_details_screen.dart';
import 'package:watandaronline/utils/colors.dart';
import 'package:watandaronline/widgets/default_button.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:ui' as ui;
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import '../global controller/languages_controller.dart';
import '../screens/neworderdetails_screen.dart';

class OrderPage extends StatefulWidget {
  OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final languagesController = Get.find<LanguagesController>();
  final dashboardController = Get.find<DashboardController>();
  final orderlistController = Get.find<OrderlistController>();

  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    orderlistController.initialpage = 1;
    orderStatus = [
      {"title": languagesController.tr("PENDING"), "value": "order_status=0"},
      {"title": languagesController.tr("SUCCESS"), "value": "order_status=1"},
      {"title": languagesController.tr("REJECTED"), "value": "order_status=2"},
    ];

    scrollController.addListener(refresh);
  }

  final box = GetStorage();

  bool isvisible = false;
  List orderStatus = [];

  String defaultValue = "";
  String secondDropDown = "";

  // String selectedStatus = "Select Status";

  TextEditingController searchController = TextEditingController();

  String search = "";

  Future<void> refresh() async {
    if (orderlistController.finalList.length >=
        (orderlistController
                .allorderlist
                .value
                .payload
                ?.pagination
                .totalItems ??
            0)) {
      print(
        "End..........................................End.....................",
      );
    } else {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        orderlistController.initialpage++;
        // print(orderlistController.initialpage);
        print("Load More...................");
        orderlistController.fetchOrderlistdata();
      } else {
        // print("nothing");
      }
    }
  }

  final TimeZoneController timeZoneController = Get.put(TimeZoneController());

  Text convertToLocalTime(String utcTimeString) {
    String localTimeString;
    try {
      // Parse the UTC time
      DateTime utcTime = DateTime.parse(utcTimeString);

      // Calculate the offset duration
      Duration offset = Duration(
        hours: int.parse(timeZoneController.hour),
        minutes: int.parse(timeZoneController.minute),
      );

      // Apply the offset (subtracting for negative)

      if (timeZoneController.sign == "+") {
        DateTime localTime = utcTime.add(offset);
        String formattedTime = DateFormat(
          'yyyy-MM-dd hh:mm:ss a',
          'en_US',
        ).format(localTime);
        localTimeString = '$formattedTime';
      } else {
        DateTime localTime = utcTime.subtract(offset);
        String formattedTime = DateFormat(
          'yyyy-MM-dd hh:mm:ss a',
          'en_US',
        ).format(localTime);

        localTimeString = '$formattedTime';
      }
    } catch (e) {
      localTimeString = '';
    }
    return Text(
      localTimeString,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    );
  }

  @override
  Widget build(BuildContext context) {
    // orderlistController.fetchOrderlistdata();
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xff010E2A),
      appBar: AppBar(
        backgroundColor: const Color(0xff010E2A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,

        title: Text(
          languagesController.tr("ORDERS"),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: .3,
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: Colors.white.withOpacity(.04),
                        border: Border.all(
                          width: 1,
                          color: Colors.white.withOpacity(.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(.12),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),

                          Icon(
                            Icons.search_rounded,
                            color: Colors.white.withOpacity(.55),
                            size: 22,
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: TextField(
                              onChanged: (value) {
                                orderlistController.finalList.clear();
                                orderlistController.initialpage = 1;
                                box.write("search_target", value.toString());
                                orderlistController.fetchOrderlistdata();
                                print(value.toString());
                              },
                              controller: searchController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: languagesController.tr(
                                  "ENTER_YOUR_NUMBER",
                                ),
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(.45),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),

                          if (searchController.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                searchController.clear();
                                orderlistController.finalList.clear();
                                orderlistController.initialpage = 1;
                                box.write("search_target", "");
                                orderlistController.fetchOrderlistdata();
                                setState(() {});
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: Colors.white.withOpacity(.55),
                                  size: 20,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isvisible = !isvisible;
                        print(isvisible);
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: isvisible
                            ? const Color(0xffF0B953)
                            : Colors.white.withOpacity(.04),
                        border: Border.all(
                          width: 1,
                          color: isvisible
                              ? const Color(0xffF0B953)
                              : Colors.white.withOpacity(.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isvisible
                                ? const Color(0xffF0B953).withOpacity(.22)
                                : Colors.blue.withOpacity(.12),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(
                            languagesController.tr("FILTER"),
                            style: TextStyle(
                              color: isvisible
                                  ? const Color(0xff010E2A)
                                  : Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(width: 8),

                          FaIcon(
                            FontAwesomeIcons.filter,
                            color: isvisible
                                ? const Color(0xff010E2A)
                                : const Color(0xffF0B953),
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0),
              Visibility(
                visible: isvisible,
                child: Container(
                  width: screenWidth,
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xff0B2A66), Color(0xff04163E)],
                    ),
                    border: Border.all(
                      width: 1,
                      color: Colors.white.withOpacity(.08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(.16),
                        blurRadius: 14,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _premiumFilterField(
                              title: languagesController.tr("ORDER_STATUS"),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  dropdownColor: const Color(0xff04163E),
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xffF0B953),
                                  ),
                                  isDense: true,
                                  value: defaultValue,
                                  isExpanded: true,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: "",
                                      child: Text(
                                        languagesController.tr("SELECT_STATUS"),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(.75),
                                        ),
                                      ),
                                    ),
                                    ...orderStatus
                                        .map<DropdownMenuItem<String>>((data) {
                                          return DropdownMenuItem(
                                            value: data['value'],
                                            child: Text(
                                              data['title'],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          );
                                        })
                                        .toList(),
                                  ],
                                  onChanged: (value) {
                                    box.write("orderstatus", value);
                                    setState(() {
                                      defaultValue = value!;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: _premiumFilterField(
                              title: languagesController.tr("SELECTED_DATE"),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      languagesController.tr("SELECTED_DATE"),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(.75),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xffF0B953),
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              orderlistController.initialpage = 1;
                              orderlistController.finalList.clear();
                              orderlistController.fetchOrderlistdata();
                              print(box.read("orderstatus"));
                            },
                            child: Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xffF0B953),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xffF0B953,
                                    ).withOpacity(.22),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  languagesController.tr("APPLY_FILTER"),
                                  style: const TextStyle(
                                    color: Color(0xff010E2A),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          GestureDetector(
                            onTap: () {
                              box.write("orderstatus", "");

                              orderlistController.initialpage = 1;
                              orderlistController.finalList.clear();

                              orderlistController.fetchOrderlistdata();

                              defaultValue = "";
                              setState(() {
                                isvisible = !isvisible;
                              });
                            },
                            child: Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.05),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.08),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  languagesController.tr("CLEAR_FILTER"),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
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
              ),
              SizedBox(height: 5),
              Obx(
                () => orderlistController.isLoading.value == false
                    ? Container(
                        child:
                            orderlistController
                                .allorderlist
                                .value
                                .data!
                                .orders
                                .isNotEmpty
                            ? SizedBox()
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      "assets/icons/empty.png",
                                      height: 80,
                                    ),
                                    Text(
                                      languagesController.tr("NO_DATA_FOUND"),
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
                      orderlistController.isLoading.value == false &&
                          orderlistController.finalList.isNotEmpty
                      ? RefreshIndicator(
                          onRefresh: refresh,
                          child: ListView.builder(
                            shrinkWrap: false,
                            physics: AlwaysScrollableScrollPhysics(),
                            controller: scrollController,
                            itemCount: orderlistController.finalList.length,
                            itemBuilder: (context, index) {
                              final data = orderlistController.finalList[index];

                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          NeworderdetailsScreen(
                                            createDate: data.createdAt
                                                .toString(),
                                            status: data.status.toString(),
                                            rejectReason: data.rejectReason
                                                .toString(),
                                            companyName: data
                                                .bundle!
                                                .service!
                                                .company!
                                                .companyName
                                                .toString(),
                                            bundleTitle: data
                                                .bundle!
                                                .bundleTitle!
                                                .toString(),
                                            rechargebleAccount: data
                                                .rechargebleAccount!
                                                .toString(),
                                            validityType: data
                                                .bundle!
                                                .validityType!
                                                .toString(),
                                            sellingPrice: data
                                                .bundle!
                                                .sellingPrice
                                                .toString(),
                                            buyingPrice: data
                                                .bundle!
                                                .buyingPrice
                                                .toString(),
                                            orderID: data.id!.toString(),
                                            resellerName: dashboardController
                                                .alldashboardData
                                                .value
                                                .data!
                                                .userInfo!
                                                .contactName
                                                .toString(),
                                            resellerPhone: dashboardController
                                                .alldashboardData
                                                .value
                                                .data!
                                                .userInfo!
                                                .phone
                                                .toString(),
                                            companyLogo: data
                                                .bundle!
                                                .service!
                                                .company!
                                                .companyLogo
                                                .toString(),
                                          ),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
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
                                      width: 1,
                                      color: Colors.white.withOpacity(.08),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(.18),
                                        blurRadius: 14,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(.05),
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(21),
                                            topRight: Radius.circular(21),
                                          ),
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Colors.white.withOpacity(
                                                .08,
                                              ),
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                  0xffF0B953,
                                                ).withOpacity(.14),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xffF0B953,
                                                  ).withOpacity(.25),
                                                ),
                                              ),
                                              child: Text(
                                                DateFormat(
                                                  'dd MMM yyyy',
                                                ).format(
                                                  DateTime.parse(
                                                    data.createdAt.toString(),
                                                  ),
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xffF0B953),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),

                                            const Spacer(),

                                            Text(
                                              "${languagesController.tr("ORDER_ID")} ",
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.white.withOpacity(
                                                  .70,
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              "#${data.id}",
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    languagesController.tr(
                                                      "RECHARGEABLE_ACCOUNT",
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.white
                                                          .withOpacity(.70),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),

                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        data.status
                                                                .toString() ==
                                                            "0"
                                                        ? const Color(
                                                            0xffF0B953,
                                                          ).withOpacity(.14)
                                                        : data.status
                                                                  .toString() ==
                                                              "1"
                                                        ? const Color(
                                                            0xff39D98A,
                                                          ).withOpacity(.14)
                                                        : const Color(
                                                            0xffFF5C5C,
                                                          ).withOpacity(.14),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          data.status
                                                                  .toString() ==
                                                              "0"
                                                          ? const Color(
                                                              0xffF0B953,
                                                            ).withOpacity(.25)
                                                          : data.status
                                                                    .toString() ==
                                                                "1"
                                                          ? const Color(
                                                              0xff39D98A,
                                                            ).withOpacity(.25)
                                                          : const Color(
                                                              0xffFF5C5C,
                                                            ).withOpacity(.25),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    data.status.toString() ==
                                                            "0"
                                                        ? languagesController
                                                              .tr("PENDING")
                                                        : data.status
                                                                  .toString() ==
                                                              "1"
                                                        ? languagesController
                                                              .tr("SUCCESS")
                                                        : languagesController
                                                              .tr("REJECTED"),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          data.status
                                                                  .toString() ==
                                                              "0"
                                                          ? const Color(
                                                              0xffF0B953,
                                                            )
                                                          : data.status
                                                                    .toString() ==
                                                                "1"
                                                          ? const Color(
                                                              0xff39D98A,
                                                            )
                                                          : const Color(
                                                              0xffFF5C5C,
                                                            ),
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 6),

                                            Text(
                                              data.rechargebleAccount
                                                  .toString(),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),

                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              child: Divider(
                                                color: Colors.white.withOpacity(
                                                  .08,
                                                ),
                                                height: 1,
                                              ),
                                            ),

                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child: _premiumOrderInfo(
                                                    title: languagesController
                                                        .tr("TITLE"),
                                                    value: data
                                                        .bundle!
                                                        .bundleTitle
                                                        .toString(),
                                                    alignCenter: false,
                                                  ),
                                                ),

                                                const SizedBox(width: 10),

                                                Expanded(
                                                  child: _premiumOrderInfo(
                                                    title: languagesController
                                                        .tr("SELL"),
                                                    value:
                                                        "${box.read("currency_code")} ${NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 2).format(double.parse(data.bundle!.sellingPrice.toString()))}",
                                                  ),
                                                ),

                                                const SizedBox(width: 10),

                                                Expanded(
                                                  child: _premiumOrderInfo(
                                                    title: languagesController
                                                        .tr("BUY"),
                                                    value:
                                                        "${box.read("currency_code")} ${NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 2).format(double.parse(data.bundle!.buyingPrice.toString()))}",
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 12),

                                            Visibility(
                                              visible:
                                                  data.bundle!.validityType
                                                      .toString() !=
                                                  "",
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 7,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withOpacity(.04),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: Colors.white
                                                        .withOpacity(.08),
                                                  ),
                                                ),
                                                child: Text(
                                                  data.bundle!.validityType
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.white
                                                        .withOpacity(.75),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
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
                          ),
                        )
                      : orderlistController.finalList.isEmpty
                      ? SizedBox()
                      : RefreshIndicator(
                          onRefresh: refresh,
                          child: ListView.builder(
                            shrinkWrap: false,
                            physics: AlwaysScrollableScrollPhysics(),
                            controller: scrollController,
                            itemCount: orderlistController.finalList.length,
                            itemBuilder: (context, index) {
                              final data = orderlistController.finalList[index];

                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          NeworderdetailsScreen(
                                            createDate: data.createdAt
                                                .toString(),
                                            status: data.status.toString(),
                                            rejectReason: data.rejectReason
                                                .toString(),
                                            companyName: data
                                                .bundle!
                                                .service!
                                                .company!
                                                .companyName
                                                .toString(),
                                            bundleTitle: data
                                                .bundle!
                                                .bundleTitle!
                                                .toString(),
                                            rechargebleAccount: data
                                                .rechargebleAccount!
                                                .toString(),
                                            validityType: data
                                                .bundle!
                                                .validityType!
                                                .toString(),
                                            sellingPrice: data
                                                .bundle!
                                                .sellingPrice
                                                .toString(),
                                            buyingPrice: data
                                                .bundle!
                                                .buyingPrice
                                                .toString(),
                                            orderID: data.id!.toString(),
                                            resellerName: dashboardController
                                                .alldashboardData
                                                .value
                                                .data!
                                                .userInfo!
                                                .contactName
                                                .toString(),
                                            resellerPhone: dashboardController
                                                .alldashboardData
                                                .value
                                                .data!
                                                .userInfo!
                                                .phone
                                                .toString(),
                                            companyLogo: data
                                                .bundle!
                                                .service!
                                                .company!
                                                .companyLogo
                                                .toString(),
                                          ),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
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
                                      width: 1,
                                      color: Colors.white.withOpacity(.08),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(.18),
                                        blurRadius: 14,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(.05),
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(21),
                                            topRight: Radius.circular(21),
                                          ),
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Colors.white.withOpacity(
                                                .08,
                                              ),
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                  0xffF0B953,
                                                ).withOpacity(.14),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xffF0B953,
                                                  ).withOpacity(.25),
                                                ),
                                              ),
                                              child: Text(
                                                DateFormat(
                                                  'dd MMM yyyy',
                                                ).format(
                                                  DateTime.parse(
                                                    data.createdAt.toString(),
                                                  ),
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xffF0B953),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),

                                            const Spacer(),

                                            Text(
                                              "${languagesController.tr("ORDER_ID")} ",
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.white.withOpacity(
                                                  .70,
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              "#${data.id}",
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    languagesController.tr(
                                                      "RECHARGEABLE_ACCOUNT",
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.white
                                                          .withOpacity(.70),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),

                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        data.status
                                                                .toString() ==
                                                            "0"
                                                        ? const Color(
                                                            0xffF0B953,
                                                          ).withOpacity(.14)
                                                        : data.status
                                                                  .toString() ==
                                                              "1"
                                                        ? const Color(
                                                            0xff39D98A,
                                                          ).withOpacity(.14)
                                                        : const Color(
                                                            0xffFF5C5C,
                                                          ).withOpacity(.14),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          data.status
                                                                  .toString() ==
                                                              "0"
                                                          ? const Color(
                                                              0xffF0B953,
                                                            ).withOpacity(.25)
                                                          : data.status
                                                                    .toString() ==
                                                                "1"
                                                          ? const Color(
                                                              0xff39D98A,
                                                            ).withOpacity(.25)
                                                          : const Color(
                                                              0xffFF5C5C,
                                                            ).withOpacity(.25),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    data.status.toString() ==
                                                            "0"
                                                        ? languagesController
                                                              .tr("PENDING")
                                                        : data.status
                                                                  .toString() ==
                                                              "1"
                                                        ? languagesController
                                                              .tr("SUCCESS")
                                                        : languagesController
                                                              .tr("REJECTED"),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          data.status
                                                                  .toString() ==
                                                              "0"
                                                          ? const Color(
                                                              0xffF0B953,
                                                            )
                                                          : data.status
                                                                    .toString() ==
                                                                "1"
                                                          ? const Color(
                                                              0xff39D98A,
                                                            )
                                                          : const Color(
                                                              0xffFF5C5C,
                                                            ),
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 6),

                                            Text(
                                              data.rechargebleAccount
                                                  .toString(),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),

                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              child: Divider(
                                                color: Colors.white.withOpacity(
                                                  .08,
                                                ),
                                                height: 1,
                                              ),
                                            ),

                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child: _premiumOrderInfo(
                                                    title: languagesController
                                                        .tr("TITLE"),
                                                    value: data
                                                        .bundle!
                                                        .bundleTitle
                                                        .toString(),
                                                    alignCenter: false,
                                                  ),
                                                ),

                                                const SizedBox(width: 10),

                                                Expanded(
                                                  child: _premiumOrderInfo(
                                                    title: languagesController
                                                        .tr("SELL"),
                                                    value:
                                                        "${box.read("currency_code")} ${NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 2).format(double.parse(data.bundle!.sellingPrice.toString()))}",
                                                  ),
                                                ),

                                                const SizedBox(width: 10),

                                                Expanded(
                                                  child: _premiumOrderInfo(
                                                    title: languagesController
                                                        .tr("BUY"),
                                                    value:
                                                        "${box.read("currency_code")} ${NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 2).format(double.parse(data.bundle!.buyingPrice.toString()))}",
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 12),

                                            Visibility(
                                              visible:
                                                  data.bundle!.validityType
                                                      .toString() !=
                                                  "",
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 7,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withOpacity(.04),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: Colors.white
                                                        .withOpacity(.08),
                                                  ),
                                                ),
                                                child: Text(
                                                  data.bundle!.validityType
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.white
                                                        .withOpacity(.75),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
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
                          ),
                        ),
                ),
              ),
              Obx(
                () => orderlistController.isLoading.value == true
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
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _premiumOrderInfo({
  required String title,
  required String value,
  bool alignCenter = true,
}) {
  return Column(
    crossAxisAlignment: alignCenter
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: [
      Text(
        title,
        textAlign: alignCenter ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          fontSize: 11,
          color: Colors.white.withOpacity(.60),
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        value,
        textAlign: alignCenter ? TextAlign.center : TextAlign.start,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class dotline extends StatelessWidget {
  const dotline({super.key});

  @override
  Widget build(BuildContext context) {
    return DottedLine(
      direction: Axis.horizontal,
      alignment: WrapAlignment.center,
      lineLength: double.infinity,
      lineThickness: 1.0,
      dashLength: 4.0,
      dashColor: Colors.black,
      dashRadius: 0.0,
      dashGapLength: 4.0,
      dashGapColor: Colors.white,
      dashGapRadius: 0.0,
    );
  }
}

class MyContainerList extends StatefulWidget {
  final int itemCount;

  MyContainerList({required this.itemCount});

  @override
  _MyContainerListState createState() => _MyContainerListState();
}

class _MyContainerListState extends State<MyContainerList> {
  int selectedIndex = 0;
  final box = GetStorage();
  final OrderlistController orderlistController = Get.put(
    OrderlistController(),
  );

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      height: 40,
      width: screenWidth,
      decoration: BoxDecoration(
        // color: Colors.red,
      ),
      child: Center(
        child: ListView.builder(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemCount: widget.itemCount,
          itemBuilder: (context, index) {
            int myindex = index + 1;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedIndex = index;
                  box.write("pageNo", "${myindex}");
                  print(box.read("pageNo"));
                  orderlistController.fetchOrderlistdata();
                });
              },
              child: Container(
                margin: EdgeInsets.only(right: 5),
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                  color: selectedIndex == index ? Colors.blue : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    myindex.toString(),
                    style: TextStyle(
                      color: selectedIndex == index
                          ? Colors.white
                          : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

Widget _premiumFilterField({required String title, required Widget child}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(.70),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 7),
      Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.white.withOpacity(.04),
          border: Border.all(width: 1, color: Colors.white.withOpacity(.08)),
        ),
        child: Center(child: child),
      ),
    ],
  );
}

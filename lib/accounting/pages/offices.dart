import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/dashboard_controller.dart';
import '../../global controller/languages_controller.dart';
import '../controllers/delete_office_controller.dart';
import '../controllers/office_list_controller.dart';
import '../controllers/office_transactions_controller.dart';
import '../controllers/statistic_controller.dart';
import '../create_counterpary_screen.dart';
import '../create_office_screen.dart';
import '../update_office_screen.dart';
import '../view_office_screen.dart';

class Offices extends StatefulWidget {
  Offices({super.key});

  @override
  State<Offices> createState() => _OfficesState();
}

class _OfficesState extends State<Offices> {
  final languagesController = Get.find<LanguagesController>();

  final statisticController = Get.find<StatisticController>();

  OfficeListController officeListController = Get.put(OfficeListController());

  final ScrollController scrollController = ScrollController();

  OfficeTransactionsListController transactionsListController = Get.put(
    OfficeTransactionsListController(),
  );
  final dashboardController = Get.find<DashboardController>();

  DeleteOfficeController deleteOfficeController = Get.put(
    DeleteOfficeController(),
  );

  Future<void> refresh() async {
    if (officeListController.finalList.length >=
        (officeListController
                .allofficelist
                .value
                .data!
                .pagination!
                .totalItems ??
            0)) {
      print(
        "End..........................................End.....................",
      );
    } else {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        officeListController.initialpage++;
        // print(orderlistController.initialpage);
        print("Load More...................");
        officeListController.fetchofficelist();
      } else {
        // print("nothing");
      }
    }
  }

  bool isQuickMenuOpen = false;
  @override
  void initState() {
    super.initState();
    officeListController.initialpage = 1;
    officeListController.finalList.clear();
    officeListController.fetchofficelist();
  }

  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.transparent,
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     setState(() {
      //       isQuickMenuOpen = !isQuickMenuOpen;
      //     });
      //   },
      //   elevation: 8,
      //   backgroundColor: Colors.transparent,
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      //   child: AnimatedSwitcher(
      //     duration: const Duration(milliseconds: 200),
      //     child: isQuickMenuOpen
      //         ? Container(
      //             key: const ValueKey("close"),
      //             height: double.infinity,
      //             width: double.infinity,
      //             decoration: BoxDecoration(
      //               color: const Color(0xFFFF4343),
      //               borderRadius: BorderRadius.circular(16),
      //             ),
      //             child: const Icon(
      //               Icons.close_rounded,
      //               color: Colors.white,
      //               size: 30,
      //             ),
      //           )
      //         : ClipRRect(
      //             key: const ValueKey("image"),
      //             borderRadius: BorderRadius.circular(16),
      //             child: SizedBox.expand(
      //               child: Image.asset(
      //                 "assets/icons/float.png",
      //                 fit: BoxFit.cover,
      //               ),
      //             ),
      //           ),
      //   ),
      // ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey.shade300,

              child: Icon(Icons.person, color: Colors.black),
            ),
            SizedBox(width: 5),
            Obx(
              () => dashboardController.isLoading.value == false
                  ? Text(
                      dashboardController
                          .alldashboardData
                          .value
                          .data!
                          .userInfo!
                          .resellerName
                          .toString(),
                      style: GoogleFonts.rubik(
                        color: Colors.black,

                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  : SizedBox(),
            ),

            // Text(
            //   languagesController.tr("OFFICES"),
            //   style: GoogleFonts.rubik(
            //     color: Colors.black,
            //     fontSize: 20,
            //     fontWeight: FontWeight.w500,
            //   ),
            // ),
            Spacer(),

            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey.shade100,

              child: Image.asset("assets/icons/bell.png", height: 25),
            ),
            SizedBox(width: 5),
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Text(languagesController.tr("LANGUAGES")),
                      content: Container(
                        height: 350,
                        width: screenWidth,
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: languagesController.alllanguagedata.length,
                          itemBuilder: (context, index) {
                            final data =
                                languagesController.alllanguagedata[index];
                            return GestureDetector(
                              onTap: () {
                                final languageName = data["name"].toString();

                                final matched = languagesController
                                    .alllanguagedata
                                    .firstWhere(
                                      (lang) => lang["name"] == languageName,
                                      orElse: () => {
                                        "isoCode": "en",
                                        "direction": "ltr",
                                      },
                                    );

                                final languageISO = matched["isoCode"]!;
                                final languageDirection = matched["direction"]!;

                                // Store selected language & direction
                                languagesController.changeLanguage(
                                  languageName,
                                );
                                box.write("language", languageName);
                                box.write("direction", languageDirection);

                                // Set locale based on ISO
                                Locale locale;
                                switch (languageISO) {
                                  case "fa":
                                    locale = Locale("fa", "IR");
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
                                  case "en":
                                  default:
                                    locale = Locale("en", "US");
                                }

                                // Set app locale
                                setState(() {
                                  EasyLocalization.of(
                                    context,
                                  )!.setLocale(locale);
                                });

                                // Pop dialog
                                Navigator.pop(context);

                                print(
                                  "🌐 Language changed to $languageName ($languageISO), Direction: $languageDirection",
                                );
                              },
                              child: Container(
                                margin: EdgeInsets.only(bottom: 5),
                                height: 45,
                                width: screenWidth,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    width: 1,
                                    color: Colors.grey.shade300,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Center(
                                        child: Text(
                                          languagesController
                                              .alllanguagedata[index]["fullname"]
                                              .toString(),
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
                    );
                  },
                );
              },
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey.shade100,

                child: Image.asset("assets/icons/gridmenu.png", height: 25),
              ),
            ),
          ],
        ),
        scrolledUnderElevation: 0.0,
        surfaceTintColor: Colors.white,
        elevation: 0.0,
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            height: screenHeight,
            width: screenWidth,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFC5E3FF)],
              ),
            ),

            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Container(
                child: Column(
                  children: [
                    Obx(() {
                      if (statisticController.isLoading.value) {
                        return Container(
                          height: 285,
                          width: screenWidth,

                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final currencies = statisticController.currencyList;
                      final selectedData =
                          statisticController.selectedCurrencyData;

                      if (currencies.isEmpty || selectedData == null) {
                        return Container(
                          height: 285,
                          width: screenWidth,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            // borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              "No balance data found",
                              style: GoogleFonts.rubik(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }

                      final double netBalance =
                          double.tryParse(selectedData.netBalance ?? "0") ?? 0;

                      final double totalPayable =
                          double.tryParse(selectedData.totalPayable ?? "0") ??
                          0;

                      final double totalReceivable =
                          double.tryParse(
                            selectedData.totalReceivable ?? "0",
                          ) ??
                          0;

                      final bool isReceivable = netBalance >= 0;

                      return Container(
                        width: screenWidth,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 8,
                            right: 8,
                            bottom: 8,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Main balance
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        "${selectedData.currencyCode ?? "--"} "
                                        "${_formatAmount(netBalance.abs())}",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.rubik(
                                          color: const Color(0xFF414C5B),
                                          fontSize: 28,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 5),
                                      child: Text(
                                        isReceivable
                                            ? "Total i Paid"
                                            : "Total i Received",
                                        style: GoogleFonts.rubik(
                                          color: const Color(0xFF455160),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),
                              Text(
                                "${selectedData.accountsCount ?? 0} Accounts  •  "
                                "${selectedData.counterpartiesCount ?? 0} Counterparties",
                                style: GoogleFonts.rubik(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),

                              const SizedBox(height: 15),

                              // Payable and Receivable
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFD),
                                  // border: Border(
                                  //   top: BorderSide(color: Colors.grey.shade200),
                                  //   bottom: BorderSide(color: Colors.grey.shade200),
                                  // ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 12,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFFFC107),
                                        ),
                                        child: Text(
                                          // "${selectedData.currencyCode ?? "--"} "
                                          "${_formatAmount(totalPayable)} Received",
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.rubik(
                                            color: const Color(0xFF344054),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        color: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 12,
                                        ),
                                        child: Text(
                                          // "${selectedData.currencyCode ?? "--"} "
                                          "${_formatAmount(totalReceivable)} Paid",
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.rubik(
                                            color: const Color(0xFF455160),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Currency list নিচে রাখা হয়েছে
                              SizedBox(
                                height: 40,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    return SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minWidth: constraints.maxWidth - 28,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(currencies.length, (
                                            index,
                                          ) {
                                            final currency = currencies[index];

                                            final bool isSelected =
                                                statisticController
                                                    .selectedCurrencyIndex
                                                    .value ==
                                                index;

                                            return Padding(
                                              padding: EdgeInsets.only(
                                                right:
                                                    index ==
                                                        currencies.length - 1
                                                    ? 0
                                                    : 8,
                                              ),
                                              child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                onTap: () {
                                                  statisticController
                                                      .selectCurrency(index);
                                                },
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 200,
                                                  ),
                                                  alignment: Alignment.center,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 15,
                                                        vertical: 8,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? const Color(
                                                            0xFF075EAC,
                                                          )
                                                        : const Color(
                                                            0xFFF1F4F8,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                    border: Border.all(
                                                      color: isSelected
                                                          ? const Color(
                                                              0xFF075EAC,
                                                            )
                                                          : Colors
                                                                .grey
                                                                .shade300,
                                                    ),
                                                    boxShadow: isSelected
                                                        ? [
                                                            BoxShadow(
                                                              color:
                                                                  const Color(
                                                                    0xFF075EAC,
                                                                  ).withOpacity(
                                                                    0.20,
                                                                  ),
                                                              blurRadius: 8,
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    3,
                                                                  ),
                                                            ),
                                                          ]
                                                        : null,
                                                  ),
                                                  child: Text(
                                                    currency.currencyCode ??
                                                        "--",
                                                    style: GoogleFonts.rubik(
                                                      color: isSelected
                                                          ? Colors.white
                                                          : const Color(
                                                              0xFF455160,
                                                            ),
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Bottom buttons
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  // gradient: LinearGradient(
                                  //   colors: [
                                  //     Color(0xFFFFB36B),
                                  //     Color(0xFFE74CD8),
                                  //     Color(0xFF7C5CFF),
                                  //   ],
                                  // ),
                                  borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFFFFB36B),
                                              Color(0xFFE74CD8),
                                              Color(0xFF7C5CFF),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: _buildStatisticAction(
                                          icon: Icons.add_rounded,
                                          title: "Office",
                                          onTap: () {
                                            Get.to(() => CreateOfficeScreen());
                                          },
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 6),

                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFFFFB36B),
                                              Color(0xFFE74CD8),
                                              Color(0xFF7C5CFF),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: _buildStatisticAction(
                                          icon: Icons.receipt_long_outlined,
                                          title: "Counter Party",
                                          onTap: () {
                                            Get.to(
                                              () => CreateCounterparyScreen(),
                                            );
                                          },
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 6),

                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFFFFB36B),
                                              Color(0xFFE74CD8),
                                              Color(0xFF7C5CFF),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: _buildStatisticAction(
                                          icon: Icons.bar_chart_rounded,
                                          title: "Reports",
                                          onTap: () {
                                            // Reports screen
                                          },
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
                    }),

                    SizedBox(height: 8),

                    Expanded(
                      child: Obx(
                        () => officeListController.isLoading.value == false
                            ? ListView.builder(
                                padding: EdgeInsets.all(0.0),
                                physics: BouncingScrollPhysics(),
                                itemCount:
                                    officeListController.finalList.length,
                                itemBuilder: (context, index) {
                                  final data =
                                      officeListController.finalList[index];

                                  return GestureDetector(
                                    onTap: () {
                                      transactionsListController.finalList
                                          .clear();
                                      transactionsListController.initialpage =
                                          1;
                                      transactionsListController
                                          .fetchtransactions(
                                            int.parse(data.id.toString()),
                                          );
                                      Get.to(
                                        () => ViewOfficeScreen(
                                          id: data.id.toString(),
                                          officeId: data.code,
                                          officeName: data.name,
                                          location: data.location,
                                          phone: data.phone,
                                          address: data.address,
                                          notes: data.notes,
                                          isactive: data.isActive.toString(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: screenWidth,
                                      margin: EdgeInsets.only(bottom: 5),
                                      padding: EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          width: 1,
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  data.name.toString(),
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.grey.shade700,
                                                  ),
                                                ),
                                                SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    Text(
                                                      languagesController.tr(
                                                        "ACCOUNTS",
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                      ),
                                                    ),
                                                    SizedBox(width: 2),
                                                    Text(
                                                      ":",
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                      ),
                                                    ),
                                                    SizedBox(width: 2),
                                                    Text(
                                                      data.accountsCount
                                                          .toString(),
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    Text(
                                                      languagesController.tr(
                                                        "TRANSACTIONS",
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                      ),
                                                    ),
                                                    SizedBox(width: 2),
                                                    Text(
                                                      ":",
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                      ),
                                                    ),
                                                    SizedBox(width: 2),
                                                    Text(
                                                      data.transactionCount
                                                          .toString(),
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (context) {
                                                  return AlertDialog(
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    contentPadding:
                                                        EdgeInsets.zero,

                                                    content: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                      child: Container(
                                                        height: 130,
                                                        width: screenWidth,
                                                        color: Colors.white,
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                vertical: 8,
                                                              ),
                                                          child: Column(
                                                            children: [
                                                              Expanded(
                                                                child: Container(
                                                                  color: Colors
                                                                      .green,
                                                                  child: Column(
                                                                    children: [
                                                                      Expanded(
                                                                        flex: 1,
                                                                        child: Container(
                                                                          color:
                                                                              Colors.white,
                                                                          child: GestureDetector(
                                                                            onTap: () {
                                                                              Get.back();
                                                                              Get.to(
                                                                                () => UpdateOfficeScreen(
                                                                                  officeid: data.id.toString(),
                                                                                  officeName: data.name,
                                                                                  phoneNumber: data.phone,
                                                                                  codeNumber: data.code.toString(),
                                                                                  location: data.location,
                                                                                  address: data.address,
                                                                                  isActive: data.isActive.toString(),
                                                                                  notes: data.notes,
                                                                                ),
                                                                              );
                                                                            },
                                                                            child: Center(
                                                                              child: Text(
                                                                                languagesController.tr(
                                                                                  "EDIT_OFFICE",
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      Container(
                                                                        height:
                                                                            1,
                                                                        width:
                                                                            screenWidth,
                                                                        color: Colors
                                                                            .grey
                                                                            .shade200,
                                                                      ),
                                                                      Expanded(
                                                                        flex: 1,
                                                                        child: GestureDetector(
                                                                          onTap: () {
                                                                            deleteOfficeController.deleteoffice(
                                                                              data.id.toString(),
                                                                            );
                                                                            Navigator.pop(
                                                                              context,
                                                                            );
                                                                          },
                                                                          child: Container(
                                                                            color:
                                                                                Colors.white,
                                                                            child: Center(
                                                                              child: Text(
                                                                                languagesController.tr(
                                                                                  "DELETE_OFFICE",
                                                                                ),
                                                                                style: TextStyle(
                                                                                  color: Colors.red,
                                                                                ),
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
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            child: Image.asset(
                                              "assets/icons/more.png",
                                              height: 25,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isQuickMenuOpen)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    isQuickMenuOpen = false;
                  });
                },
                child: Container(color: Colors.black.withOpacity(0.18)),
              ),
            ),

          AnimatedPositioned(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            right: isQuickMenuOpen ? 16 : -320,
            bottom: 85,
            child: _buildQuickActionMenu(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionMenu() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: isQuickMenuOpen ? 1 : 0,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.72,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickMenuItem(
              title: "I Received Money",
              icon: Icons.south_west_rounded,
              startColor: const Color(0xFF00B45A),
              endColor: const Color(0xFF00B45A),
              onTap: () {
                setState(() {
                  isQuickMenuOpen = false;
                });

                // Received Money screen
              },
            ),

            const SizedBox(height: 18),

            _buildQuickMenuItem(
              title: "I Gave Money",
              icon: Icons.north_east_rounded,
              startColor: const Color(0xFFFF9A8B),
              endColor: const Color(0xFFB45CFF),
              onTap: () {
                setState(() {
                  isQuickMenuOpen = false;
                });

                // Gave Money screen
              },
            ),

            const SizedBox(height: 18),

            _buildQuickMenuItem(
              title: "Product Purchased",
              icon: Icons.shopping_cart_checkout_rounded,
              startColor: const Color(0xFF00B45A),
              endColor: const Color(0xFF00B45A),
              onTap: () {
                setState(() {
                  isQuickMenuOpen = false;
                });

                // Product Purchased screen
              },
            ),

            const SizedBox(height: 18),

            _buildQuickMenuItem(
              title: "Product Sold",
              icon: Icons.sell_outlined,
              startColor: const Color(0xFFFF9A8B),
              endColor: const Color(0xFF8C5CFF),
              onTap: () {
                setState(() {
                  isQuickMenuOpen = false;
                });

                // Product Sold screen
              },
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildQuickMenuItem({
  required String title,
  required IconData icon,
  required Color startColor,
  required Color endColor,
  required VoidCallback onTap,
}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [startColor, endColor]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    colors: [startColor, endColor],
                  ).createShader(bounds);
                },
                child: Text(
                  title,
                  style: GoogleFonts.rubik(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    ),
  );
}

class officeDialog extends StatelessWidget {
  officeDialog({super.key});

  final languagesController = Get.find<LanguagesController>();

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    return Container(
      height: 230,
      width: screenWidth,
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Expanded(
              child: Container(
                color: Colors.green,
                child: Column(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Container(
                        color: Colors.white,
                        child: Center(
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(
                                      Icons.close,
                                      color: Colors.grey.shade700,
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Get.to(() => ViewOfficeScreen());
                                },

                                child: Text(
                                  languagesController.tr("VIEW_OFFICE"),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 1,
                      width: screenWidth,
                      color: Colors.grey.shade200,
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        color: Colors.white,
                        child: Center(
                          child: Text(languagesController.tr("EDIT_OFFICE")),
                        ),
                      ),
                    ),
                    Container(
                      height: 1,
                      width: screenWidth,
                      color: Colors.grey.shade200,
                    ),
                    Expanded(
                      flex: 1,
                      child: Container(
                        color: Colors.white,
                        child: Center(
                          child: Text(
                            languagesController.tr("DELETE_OFFICE"),
                            style: TextStyle(color: Colors.red),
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
    );
  }
}

Widget _buildStatisticAction({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
}) {
  return Material(
    color: Colors.white.withOpacity(0.08),
    borderRadius: BorderRadius.circular(8),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.rubik(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _formatAmount(double amount) {
  if (amount == amount.roundToDouble()) {
    return amount.toStringAsFixed(0);
  }

  return amount.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

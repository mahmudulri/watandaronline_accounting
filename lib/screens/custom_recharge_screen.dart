import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lottie/lottie.dart';
import 'package:watandaronline/controllers/company_controller.dart';
import 'package:watandaronline/controllers/country_list_controller.dart';
import 'package:watandaronline/controllers/custom_history_controller.dart';
import 'package:watandaronline/controllers/custom_recharge_controller.dart';
import 'package:watandaronline/controllers/dashboard_controller.dart';
import 'package:watandaronline/utils/colors.dart';
import 'package:watandaronline/widgets/default_button.dart';
import '../controllers/conversation_controller.dart';
import '../controllers/currency_controller_new.dart';
import '../controllers/recharge_config_controller.dart';
import '../controllers/setting_controller.dart';
import '../global controller/languages_controller.dart';
import 'neworderdetails_screen.dart';

class CustomRechargeScreen extends StatefulWidget {
  CustomRechargeScreen({super.key});

  @override
  State<CustomRechargeScreen> createState() => _CustomRechargeScreenState();
}

class _CustomRechargeScreenState extends State<CustomRechargeScreen> {
  final languagesController = Get.find<LanguagesController>();

  final countryListController = Get.find<CountryListController>();
  final customrechargeController = Get.find<CustomRechargeController>();

  final customhistoryController = Get.find<CustomHistoryController>();
  final ScrollController scrollController = ScrollController();

  ConversationController conversationController = Get.put(
    ConversationController(),
  );

  final settingController = Get.find<SettingController>();

  int selectedIndex = 0;
  final box = GetStorage();

  Future<void> refresh() async {
    final int totalPages =
        customhistoryController
            .allorderlist
            .value
            .payload
            ?.pagination!
            .totalPages ??
        0;
    final int currentPage = customhistoryController.initialpage;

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
      customhistoryController.initialpage++;

      // Prevent fetching if the next page exceeds total pages
      if (customhistoryController.initialpage <= totalPages) {
        print("Load More...................");
        customhistoryController.fetchHistory();
      } else {
        customhistoryController.initialpage =
            totalPages; // Reset to the last valid page
        print("Already on the last page");
      }
    }
  }

  CompanyController companyController = Get.put(CompanyController());
  CurrencyController currencyController = Get.put(CurrencyController());

  final configController = Get.find<RechargeConfigController>();

  @override
  void initState() {
    super.initState();

    customhistoryController.finalList.clear();
    customhistoryController.initialpage = 1;
    // historyController.fetchHistory();
    currencyController.fetchCurrency();

    customhistoryController.fetchHistory();

    scrollController.addListener(refresh);
    customrechargeController.numberController.addListener(() {
      final text = customrechargeController.numberController.text;
      companyController.matchCompanyByPhoneNumber(text);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {});
  }

  final dashboardController = Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: Icon(Icons.arrow_back, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0.0,
        centerTitle: true,
        title: Text(
          languagesController.tr("DIRECT_RECHARGE"),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            children: [
              Container(
                height: 290,
                width: screenWidth,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.defaultColor.withOpacity(0.15),
                      AppColors.defaultColor.withOpacity(0.05),
                      Colors.white.withOpacity(0.9),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.defaultColor.withOpacity(0.2),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                      spreadRadius: -5,
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.9),
                      blurRadius: 10,
                      offset: Offset(-5, -5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        height: 62,
                        width: screenWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.95),
                              Colors.white.withOpacity(0.85),
                            ],
                          ),
                          border: Border.all(
                            width: 2,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.defaultColor.withOpacity(0.15),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.defaultColor.withOpacity(0.2),
                                      AppColors.defaultColor.withOpacity(0.1),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.defaultColor.withOpacity(
                                        0.2,
                                      ),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  "assets/icons/phone.png",
                                  height: 22,
                                  color: AppColors.defaultColor,
                                ),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: TextField(
                                  controller:
                                      customrechargeController.numberController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(
                                      int.parse(box.read("maxlength")),
                                    ),
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                  decoration: InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    border: InputBorder.none,
                                    hintText: languagesController.tr(
                                      "PHONE_NUMBER",
                                    ),
                                    hintStyle: TextStyle(
                                      color: Colors.grey[400],
                                      fontWeight: FontWeight.w400,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                              Obx(() {
                                final company =
                                    companyController.matchedCompany.value;
                                return AnimatedContainer(
                                  duration: Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: company == null
                                        ? LinearGradient(
                                            colors: [
                                              Colors.grey[100]!,
                                              Colors.grey[50]!,
                                            ],
                                          )
                                        : null,
                                    color: company != null
                                        ? Colors.white
                                        : null,
                                    border: Border.all(
                                      color: company == null
                                          ? Colors.grey[200]!
                                          : AppColors.defaultColor.withOpacity(
                                              0.3,
                                            ),
                                      width: 2,
                                    ),
                                    boxShadow: company != null
                                        ? [
                                            BoxShadow(
                                              color: AppColors.defaultColor
                                                  .withOpacity(0.2),
                                              blurRadius: 8,
                                              offset: Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                    image: company != null
                                        ? DecorationImage(
                                            image: NetworkImage(
                                              company.companyLogo ?? '',
                                            ),
                                            fit: BoxFit.contain,
                                          )
                                        : null,
                                  ),
                                  child: company == null
                                      ? Icon(
                                          Icons.sim_card_rounded,
                                          color: Colors.grey[300],
                                          size: 28,
                                        )
                                      : null,
                                );
                              }),
                            ],
                          ),
                        ),
                      ),

                      Container(
                        height: 62,
                        width: screenWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.95),
                              Colors.white.withOpacity(0.85),
                            ],
                          ),
                          border: Border.all(
                            width: 2,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.defaultColor.withOpacity(0.15),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.green[400]!.withOpacity(0.2),
                                      Colors.green[300]!.withOpacity(0.1),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.green.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  "assets/icons/money.png",
                                  height: 22,
                                  color: Colors.green[700],
                                ),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: TextField(
                                  onChanged: (value) {
                                    conversationController.inputAmount.value =
                                        double.tryParse(value) ?? 0.0;
                                  },
                                  controller:
                                      customrechargeController.amountController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    CustomAmountFormatter(),
                                  ],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                  decoration: InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    border: InputBorder.none,
                                    hintText: languagesController.tr("AMOUNT"),
                                    hintStyle: TextStyle(
                                      color: Colors.grey[400],
                                      fontWeight: FontWeight.w400,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.defaultColor.withOpacity(0.08),
                              Colors.white,
                              Colors.grey[50]!,
                            ],
                          ),
                          border: Border.all(
                            width: 2,
                            color: Colors.white.withOpacity(0.7),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.defaultColor.withOpacity(0.12),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        height: 80,
                        child: Obx(() {
                          final convertedList = conversationController
                              .getConvertedValues();

                          if (convertedList.isEmpty) {
                            return Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    color: Colors.grey[400],
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Enter amount to see conversion",
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          final item = convertedList.first;
                          double baseValue = item['value'];
                          final configData =
                              configController.allsettings.value.data;
                          double adjustPercent =
                              double.tryParse(configData?.adjustValue ?? "0") ??
                              0;
                          bool isIncrease =
                              configData?.adjustType == "increase";
                          double buyingPrice = baseValue;
                          double adjustedPrice = isIncrease
                              ? baseValue + (baseValue * adjustPercent / 100)
                              : baseValue - (baseValue * adjustPercent / 100);
                          final sellingType = configData?.sellingAdjustType;
                          final sellingValueStr =
                              configData?.sellingAdjustValue;
                          double sellingPrice;

                          if (sellingValueStr == null ||
                              sellingValueStr.isEmpty) {
                            sellingPrice =
                                adjustedPrice + (adjustedPrice * 5 / 100);
                          } else {
                            double sellingPercent =
                                double.tryParse(sellingValueStr) ?? 0;
                            bool sellingIncrease = sellingType == "increase";
                            sellingPrice = sellingIncrease
                                ? adjustedPrice +
                                      (adjustedPrice * sellingPercent / 100)
                                : adjustedPrice -
                                      (adjustedPrice * sellingPercent / 100);
                          }

                          return Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            child: Row(
                              children: [
                                // Buying Price
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.orange[50]!,
                                          Colors.orange[50]!.withOpacity(0.3),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.orange[200]!,
                                        width: 1.5,
                                      ),
                                    ),
                                    padding: EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.orange[100],
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Icon(
                                                Icons.arrow_downward_rounded,
                                                size: 12,
                                                color: Colors.orange[700],
                                              ),
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              "Buying",
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.orange[700],
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              "${item['symbol']}",
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: Colors.orange[400],
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),

                                        Text(
                                          buyingPrice.toStringAsFixed(2),
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.orange[800],
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                SizedBox(width: 12),

                                // Selling Price
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.green[50]!,
                                          Colors.green[50]!.withOpacity(0.3),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.green[200]!,
                                        width: 1.5,
                                      ),
                                    ),
                                    padding: EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.green[100],
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Icon(
                                                Icons.arrow_upward_rounded,
                                                size: 12,
                                                color: Colors.green[700],
                                              ),
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              "Selling",
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.green[700],
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              "${item['symbol']}",
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: Colors.green[400],
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),

                                        Text(
                                          sellingPrice.toStringAsFixed(2),
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.green[800],
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      DefaultButton(
                        buttonName: languagesController.tr("RECHARGE_NOW"),
                        onPressed: () {
                          if (customrechargeController
                                  .numberController
                                  .text
                                  .isNotEmpty &&
                              customrechargeController
                                  .amountController
                                  .text
                                  .isNotEmpty) {
                            if (customrechargeController
                                    .numberController
                                    .text
                                    .length
                                    .toString() !=
                                box.read("maxlength")) {
                              Get.snackbar(
                                languagesController.tr("LENGTH_ERROR"),
                                languagesController.tr(
                                  "DO_NOT_MATCH_THE_NUMBER_LENGTH",
                                ),
                              );
                            } else {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    contentPadding: EdgeInsets.all(0.0),
                                    content: Container(
                                      height: 250,
                                      width: screenWidth,
                                      child: Obx(() {
                                        if (customrechargeController
                                            .isLoading
                                            .value) {
                                          return Center(
                                            child: Container(
                                              height: 220,
                                              width: 220,
                                              child: Lottie.asset(
                                                'assets/loties/loading-01.json',
                                              ),
                                            ),
                                          );
                                        } else if (customrechargeController
                                            .loadsuccess
                                            .value) {
                                          Future.delayed(
                                            Duration(seconds: 2),
                                            () {
                                              Navigator.of(
                                                context,
                                              ).pop(); // Close the dialog
                                            },
                                          );
                                          return Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                height: 180,
                                                width: 180,
                                                child: Lottie.asset(
                                                  'assets/loties/loadsuccess.json',
                                                ),
                                              ),
                                              SizedBox(height: 20),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.defaultColor,
                                                ),
                                                onPressed: () {
                                                  customrechargeController
                                                          .loadsuccess
                                                          .value =
                                                      false; // Reset success state
                                                  Navigator.pop(context);
                                                },
                                                child: Text(
                                                  languagesController.tr(
                                                    "CLOSE",
                                                  ),
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        } else {
                                          return Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                languagesController.tr(
                                                  "DO_YOU_WANT_TO_CONFIRM",
                                                ),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 17,
                                                ),
                                              ),
                                              SizedBox(height: 40),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  ElevatedButton(
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              AppColors
                                                                  .defaultColor,
                                                        ),
                                                    onPressed: () {
                                                      customrechargeController
                                                              .loadsuccess
                                                              .value =
                                                          false; // Reset success state
                                                      Navigator.pop(context);
                                                    },
                                                    child: Text(
                                                      languagesController.tr(
                                                        "CANCEL",
                                                      ),
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 10),
                                                  ElevatedButton(
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.green,
                                                        ),
                                                    onPressed: () {
                                                      customrechargeController
                                                          .placeOrder();
                                                    },
                                                    child: Text(
                                                      languagesController.tr(
                                                        "CONFIRM",
                                                      ),
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          );
                                        }
                                      }),
                                    ),
                                  );
                                },
                              );
                            }
                          } else {
                            Get.snackbar(
                              languagesController.tr("ERROR"),
                              languagesController.tr("FILL_DATA_CORRECTLY"),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 5),

              Obx(
                () => customhistoryController.isLoading.value == false
                    ? Container(
                        child:
                            customhistoryController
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
                      customhistoryController.isLoading.value == false &&
                          customhistoryController.finalList.isNotEmpty
                      ? RefreshIndicator(
                          onRefresh: refresh,
                          child: ListView.separated(
                            shrinkWrap: false,
                            physics: AlwaysScrollableScrollPhysics(),
                            controller: scrollController,
                            separatorBuilder: (context, index) {
                              return SizedBox(height: 5);
                            },
                            itemCount: customhistoryController.finalList.length,
                            itemBuilder: (context, index) {
                              final data =
                                  customhistoryController.finalList[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => OrderSuccessScreen(
                                        createDate: data.createdAt.toString(),
                                        status: data.status.toString(),
                                        rejectReason: data.rejectReason
                                            .toString(),
                                        companyName: data
                                            .bundle!
                                            .service!
                                            .company!
                                            .companyName
                                            .toString(),
                                        amount: data.bundle.amount.toString(),
                                        bundleTitle: data.bundle!.bundleTitle!
                                            .toString(),
                                        rechargebleAccount: data
                                            .rechargebleAccount!
                                            .toString(),
                                        // validityType:
                                        //     data.bundle!.validityType!.toString(),
                                        sellingPrice: data.bundle!.sellingPrice
                                            .toString(),
                                        // amount: data.bundle!.amount.toString(),
                                        buyingPrice: data.bundle!.buyingPrice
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
                                  height: 50,
                                  width: screenWidth,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: AppColors.listbuilderboxColor,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(5.0),
                                    child: Row(
                                      children: [
                                        Container(
                                          height: 40,
                                          width: 40,
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              fit: BoxFit.fill,
                                              image: NetworkImage(
                                                data
                                                    .bundle!
                                                    .service!
                                                    .company!
                                                    .companyLogo
                                                    .toString(),
                                              ),
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          flex: 2,
                                          child: Padding(
                                            padding: EdgeInsets.only(left: 5),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    data.bundle!.bundleTitle
                                                        .toString(),
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  data.rechargebleAccount
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          flex: 2,
                                          child: Row(
                                            children: [
                                              // Text(
                                              //   NumberFormat.currency(
                                              //     locale: 'en_US',
                                              //     symbol: '',
                                              //     decimalDigits: 2,
                                              //   ).format(
                                              //     double.parse(
                                              //       data.bundle!.sellingPrice
                                              //           .toString(),
                                              //     ),
                                              //   ),
                                              //   style: TextStyle(
                                              //     fontSize: 11,
                                              //     fontWeight: FontWeight.w600,
                                              //   ),
                                              // ),
                                              // SizedBox(
                                              //   width: 2,
                                              // ),
                                              Text(
                                                data.bundle!.amount.toString(),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 15,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Container(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  data.status.toString() == "0"
                                                      ? languagesController.tr(
                                                          "PENDING",
                                                        )
                                                      : data.status
                                                                .toString() ==
                                                            "1"
                                                      ? languagesController.tr(
                                                          "CONFIRMED",
                                                        )
                                                      : languagesController.tr(
                                                          "REJECTED",
                                                        ),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(10.0),
                                            child: Image.asset(
                                              data.status.toString() == "0"
                                                  ? "assets/icons/pending.png"
                                                  : data.status.toString() ==
                                                        "1"
                                                  ? "assets/icons/success.png"
                                                  : "assets/icons/reject.png",
                                              height: 26,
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
                      : customhistoryController.finalList.isEmpty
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
                            itemCount: customhistoryController.finalList.length,
                            itemBuilder: (context, index) {
                              final data =
                                  customhistoryController.finalList[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => OrderSuccessScreen(
                                        createDate: data.createdAt.toString(),
                                        status: data.status.toString(),
                                        rejectReason: data.rejectReason
                                            .toString(),
                                        companyName: data
                                            .bundle!
                                            .service!
                                            .company!
                                            .companyName
                                            .toString(),
                                        amount: data.bundle.amount.toString(),
                                        bundleTitle: data.bundle!.bundleTitle!
                                            .toString(),
                                        rechargebleAccount: data
                                            .rechargebleAccount!
                                            .toString(),
                                        // validityType:
                                        //     data.bundle!.validityType!.toString(),
                                        sellingPrice: data.bundle!.sellingPrice
                                            .toString(),
                                        // amount: data.bundle!.amount.toString(),
                                        buyingPrice: data.bundle!.buyingPrice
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
                                  height: 50,
                                  width: screenWidth,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: AppColors.listbuilderboxColor,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(5.0),
                                    child: Row(
                                      children: [
                                        Container(
                                          height: 40,
                                          width: 40,
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              fit: BoxFit.fill,
                                              image: NetworkImage(
                                                data
                                                    .bundle!
                                                    .service!
                                                    .company!
                                                    .companyLogo
                                                    .toString(),
                                              ),
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          flex: 2,
                                          child: Padding(
                                            padding: EdgeInsets.only(left: 5),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    data.bundle!.bundleTitle
                                                        .toString(),
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  data.rechargebleAccount
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 12,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Expanded(
                                          flex: 2,
                                          child: Row(
                                            children: [
                                              // Text(
                                              //   NumberFormat.currency(
                                              //     locale: 'en_US',
                                              //     symbol: '',
                                              //     decimalDigits: 2,
                                              //   ).format(
                                              //     double.parse(
                                              //       data.bundle!.sellingPrice
                                              //           .toString(),
                                              //     ),
                                              //   ),
                                              //   style: TextStyle(
                                              //     fontSize: 11,
                                              //     fontWeight: FontWeight.w600,
                                              //   ),
                                              // ),
                                              // SizedBox(
                                              //   width: 2,
                                              // ),
                                              Text(
                                                data.bundle!.amount.toString(),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 15,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Container(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  data.status.toString() == "0"
                                                      ? languagesController.tr(
                                                          "PENDING",
                                                        )
                                                      : data.status
                                                                .toString() ==
                                                            "1"
                                                      ? languagesController.tr(
                                                          "CONFIRMED",
                                                        )
                                                      : languagesController.tr(
                                                          "REJECTED",
                                                        ),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(10.0),
                                            child: Image.asset(
                                              data.status.toString() == "0"
                                                  ? "assets/icons/pending.png"
                                                  : data.status.toString() ==
                                                        "1"
                                                  ? "assets/icons/success.png"
                                                  : "assets/icons/reject.png",
                                              height: 26,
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
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomAmountFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Check if the input is empty
    if (newValue.text.isEmpty) {
      return TextEditingValue.empty;
    }

    // Parse the input to an integer
    final intValue = int.tryParse(newValue.text);

    // If parsing fails or the value is less than 1, revert to old value
    if (intValue == null || intValue < 1) {
      return oldValue;
    }

    // Allow the new value if it's valid
    return newValue;
  }
}

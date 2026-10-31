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

    box.write("maxlength", "10");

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
      backgroundColor: const Color(0xff010E2A),
      appBar: AppBar(
        backgroundColor: const Color(0xff010E2A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xffF0B953),
            size: 20,
          ),
        ),

        title: GestureDetector(
          onTap: () {
            print(box.read("maxlength"));
          },
          child: Text(
            languagesController.tr("DIRECT_RECHARGE"),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff020824), Color(0xff041B45), Color(0xff00112F)],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          child: Column(
            children: [
              Container(
                width: screenWidth,
                child: Column(
                  children: [
                    /// PHONE INPUT
                    _watandarInputBox(
                      child: Row(
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xff123B72).withOpacity(.65),
                              border: Border.all(
                                color: const Color(0xff2A8BFF).withOpacity(.45),
                                width: 1,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.phone,
                                color: Colors.white,
                                size: 27,
                              ),
                            ),
                          ),

                          const SizedBox(width: 14),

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
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: languagesController.tr(
                                  "PHONE_NUMBER",
                                ),
                                hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(.55),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),

                          Obx(() {
                            final company =
                                companyController.matchedCompany.value;

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                              width: 40,
                              height: 40,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: Colors.white.withOpacity(.08),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.10),
                                ),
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
                                      color: Colors.white.withOpacity(.45),
                                      size: 26,
                                    )
                                  : null,
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    /// AMOUNT INPUT
                    _watandarInputBox(
                      child: Row(
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xff123B72).withOpacity(.65),
                              border: Border.all(
                                color: const Color(0xff2A8BFF).withOpacity(.45),
                                width: 1,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Colors.white,
                                size: 27,
                              ),
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: TextField(
                              onChanged: (value) {
                                conversationController.inputAmount.value =
                                    double.tryParse(value) ?? 0.0;
                              },
                              controller:
                                  customrechargeController.amountController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.left,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                CustomAmountFormatter(),
                              ],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: .4,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: languagesController.tr("AMOUNT"),
                                hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(.38),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    /// SELLING / BUYING CARD
                    Obx(() {
                      final convertedList = conversationController
                          .getConvertedValues();

                      if (convertedList.isEmpty) {
                        return Directionality(
                          textDirection: TextDirection.ltr,
                          child: Container(
                            height: 88,
                            width: double.infinity,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              color: Colors.white.withOpacity(.045),
                              border: Border.all(
                                color: const Color(0xff2A8BFF).withOpacity(.35),
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              "Enter amount to see conversion",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(.55),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }

                      final item = convertedList.first;
                      double baseValue = item['value'];

                      final configData =
                          configController.allsettings.value.data;

                      double adjustPercent =
                          double.tryParse(configData?.adjustValue ?? "0") ?? 0;

                      bool isIncrease = configData?.adjustType == "increase";

                      double buyingPrice = baseValue;

                      double adjustedPrice = isIncrease
                          ? baseValue + (baseValue * adjustPercent / 100)
                          : baseValue - (baseValue * adjustPercent / 100);

                      final sellingType = configData?.sellingAdjustType;
                      final sellingValueStr = configData?.sellingAdjustValue;

                      double sellingPrice;

                      if (sellingValueStr == null || sellingValueStr.isEmpty) {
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

                      return Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          children: [
                            Expanded(
                              child: _watandarRateCard(
                                label: languagesController.tr("SELLING"),
                                symbol: "${item['symbol']}",
                                price: sellingPrice.toStringAsFixed(2),
                                isSelling: true,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: _watandarRateCard(
                                label: languagesController.tr("BUYING"),
                                symbol: "${item['symbol']}",
                                price: buyingPrice.toStringAsFixed(2),
                                isSelling: false,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 8),

                    /// RECHARGE NOW BUTTON - ICON OVERLAP FIXED
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: const Color(0xff061846),
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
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
                                    backgroundColor: const Color(0xff04163E),
                                    contentPadding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    content: SizedBox(
                                      height: 250,
                                      width: screenWidth,
                                      child: Obx(() {
                                        if (customrechargeController
                                            .isLoading
                                            .value) {
                                          return Center(
                                            child: SizedBox(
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
                                            const Duration(seconds: 2),
                                            () {
                                              Navigator.of(context).pop();
                                            },
                                          );

                                          return Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                height: 180,
                                                width: 180,
                                                child: Lottie.asset(
                                                  'assets/loties/loadsuccess.json',
                                                ),
                                              ),

                                              const SizedBox(height: 20),

                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(
                                                    0xffF0B953,
                                                  ),
                                                ),
                                                onPressed: () {
                                                  customrechargeController
                                                          .loadsuccess
                                                          .value =
                                                      false;
                                                  Navigator.pop(context);
                                                },
                                                child: Text(
                                                  languagesController.tr(
                                                    "CLOSE",
                                                  ),
                                                  style: const TextStyle(
                                                    color: Color(0xff010E2A),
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
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 18,
                                                    ),
                                                child: Text(
                                                  languagesController.tr(
                                                    "DO_YOU_WANT_TO_CONFIRM",
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 17,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),

                                              const SizedBox(height: 40),

                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  ElevatedButton(
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.redAccent,
                                                        ),
                                                    onPressed: () {
                                                      customrechargeController
                                                              .loadsuccess
                                                              .value =
                                                          false;
                                                      Navigator.pop(context);
                                                    },
                                                    child: Text(
                                                      languagesController.tr(
                                                        "CANCEL",
                                                      ),
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),

                                                  const SizedBox(width: 10),

                                                  ElevatedButton(
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              const Color(
                                                                0xffF0B953,
                                                              ),
                                                        ),
                                                    onPressed: () {
                                                      customrechargeController
                                                          .placeOrder();
                                                    },
                                                    child: Text(
                                                      languagesController.tr(
                                                        "CONFIRM",
                                                      ),
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xff010E2A,
                                                        ),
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
                        child: Ink(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xffFFD53A), Color(0xffFFB20B)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xffFFB20B).withOpacity(.22),
                                blurRadius: 18,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                const SizedBox(width: 44),

                                Expanded(
                                  child: Center(
                                    child: Text(
                                      languagesController.tr("RECHARGE_NOW"),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xff061846),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),

                                Container(
                                  height: 40,
                                  width: 40,
                                  decoration: const BoxDecoration(
                                    color: Color(0xff08265B),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.flash_on_rounded,
                                    color: Color(0xffFFC425),
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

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

              SizedBox(height: 8),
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
                                            amount: data.bundle.amount
                                                .toString(),
                                            bundleTitle: data
                                                .bundle!
                                                .bundleTitle!
                                                .toString(),
                                            rechargebleAccount: data
                                                .rechargebleAccount!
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
                                  height: 60,
                                  width: screenWidth,

                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        const Color(
                                          0xff0C4E7A,
                                        ).withOpacity(.78),
                                        const Color(
                                          0xff042350,
                                        ).withOpacity(.84),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: const Color(
                                        0xff358ED3,
                                      ).withOpacity(.42),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(.15),
                                        blurRadius: 9,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    textDirection: TextDirection.ltr,
                                    children: [
                                      /// COMPANY LOGO - LEFT SIDE
                                      Container(
                                        height: 48,
                                        width: 48,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xff061A43),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                .16,
                                              ),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Container(
                                            height: 38,
                                            width: 38,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              image: DecorationImage(
                                                fit: BoxFit.cover,
                                                image: NetworkImage(
                                                  data
                                                      .bundle!
                                                      .service!
                                                      .company!
                                                      .companyLogo
                                                      .toString(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 10),

                                      /// TITLE + NUMBER
                                      Expanded(
                                        flex: 3,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          textDirection: TextDirection.ltr,
                                          children: [
                                            Text(
                                              data.bundle!.bundleTitle
                                                  .toString(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left,
                                              style: const TextStyle(
                                                color: Colors.yellowAccent,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              data.rechargebleAccount
                                                  .toString(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left,
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  .62,
                                                ),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: .2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      /// AMOUNT
                                      Expanded(
                                        flex: 2,
                                        child: Center(
                                          child: Text(
                                            data.bundle!.amount.toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 17,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),

                                      /// STATUS TEXT
                                      Expanded(
                                        flex: 2,
                                        child: Center(
                                          child: Text(
                                            data.status.toString() == "0"
                                                ? languagesController.tr(
                                                    "PENDING",
                                                  )
                                                : data.status.toString() == "1"
                                                ? languagesController.tr(
                                                    "CONFIRMED",
                                                  )
                                                : languagesController.tr(
                                                    "REJECTED",
                                                  ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color:
                                                  data.status.toString() == "0"
                                                  ? const Color(0xffF0B953)
                                                  : data.status.toString() ==
                                                        "1"
                                                  ? const Color(0xff39D98A)
                                                  : const Color(0xffFF5C5C),
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 6),

                                      /// STATUS ICON - RIGHT SIDE
                                      Container(
                                        height: 36,
                                        width: 36,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: data.status.toString() == "0"
                                              ? const Color(
                                                  0xffF0B953,
                                                ).withOpacity(.14)
                                              : data.status.toString() == "1"
                                              ? const Color(
                                                  0xff39D98A,
                                                ).withOpacity(.14)
                                              : const Color(
                                                  0xffFF5C5C,
                                                ).withOpacity(.14),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                          ),
                                        ),
                                        child: Center(
                                          child: Image.asset(
                                            data.status.toString() == "0"
                                                ? "assets/icons/pending.png"
                                                : data.status.toString() == "1"
                                                ? "assets/icons/success.png"
                                                : "assets/icons/reject.png",
                                            height: 21,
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
                                            amount: data.bundle.amount
                                                .toString(),
                                            bundleTitle: data
                                                .bundle!
                                                .bundleTitle!
                                                .toString(),
                                            rechargebleAccount: data
                                                .rechargebleAccount!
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
                                  height: 60,
                                  width: screenWidth,

                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        const Color(
                                          0xff0C4E7A,
                                        ).withOpacity(.78),
                                        const Color(
                                          0xff042350,
                                        ).withOpacity(.84),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: const Color(
                                        0xff358ED3,
                                      ).withOpacity(.42),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(.15),
                                        blurRadius: 9,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    textDirection: TextDirection.ltr,
                                    children: [
                                      /// COMPANY LOGO - LEFT SIDE
                                      Container(
                                        height: 48,
                                        width: 48,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xff061A43),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                .16,
                                              ),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Container(
                                            height: 38,
                                            width: 38,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              image: DecorationImage(
                                                fit: BoxFit.cover,
                                                image: NetworkImage(
                                                  data
                                                      .bundle!
                                                      .service!
                                                      .company!
                                                      .companyLogo
                                                      .toString(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 10),

                                      /// TITLE + NUMBER
                                      Expanded(
                                        flex: 3,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          textDirection: TextDirection.ltr,
                                          children: [
                                            Text(
                                              data.bundle!.bundleTitle
                                                  .toString(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left,
                                              style: const TextStyle(
                                                color: Colors.yellowAccent,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              data.rechargebleAccount
                                                  .toString(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left,
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  .62,
                                                ),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: .2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      /// AMOUNT
                                      Expanded(
                                        flex: 2,
                                        child: Center(
                                          child: Text(
                                            data.bundle!.amount.toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 17,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),

                                      /// STATUS TEXT
                                      Expanded(
                                        flex: 2,
                                        child: Center(
                                          child: Text(
                                            data.status.toString() == "0"
                                                ? languagesController.tr(
                                                    "PENDING",
                                                  )
                                                : data.status.toString() == "1"
                                                ? languagesController.tr(
                                                    "CONFIRMED",
                                                  )
                                                : languagesController.tr(
                                                    "REJECTED",
                                                  ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color:
                                                  data.status.toString() == "0"
                                                  ? const Color(0xffF0B953)
                                                  : data.status.toString() ==
                                                        "1"
                                                  ? const Color(0xff39D98A)
                                                  : const Color(0xffFF5C5C),
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 6),

                                      /// STATUS ICON - RIGHT SIDE
                                      Container(
                                        height: 36,
                                        width: 36,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: data.status.toString() == "0"
                                              ? const Color(
                                                  0xffF0B953,
                                                ).withOpacity(.14)
                                              : data.status.toString() == "1"
                                              ? const Color(
                                                  0xff39D98A,
                                                ).withOpacity(.14)
                                              : const Color(
                                                  0xffFF5C5C,
                                                ).withOpacity(.14),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                          ),
                                        ),
                                        child: Center(
                                          child: Image.asset(
                                            data.status.toString() == "0"
                                                ? "assets/icons/pending.png"
                                                : data.status.toString() == "1"
                                                ? "assets/icons/success.png"
                                                : "assets/icons/reject.png",
                                            height: 21,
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

Widget _premiumInputBox({required Widget child}) {
  return Container(
    height: 62,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: Colors.white.withOpacity(.04),
      border: Border.all(color: Colors.white.withOpacity(.08)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.12),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: child,
    ),
  );
}

Widget _premiumCircleIcon({required String icon, required Color color}) {
  return Container(
    height: 40,
    width: 40,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(.08),
      border: Border.all(color: Colors.white.withOpacity(.08)),
    ),
    child: Center(child: Image.asset(icon, height: 22, color: color)),
  );
}

Widget _premiumPriceText({
  required String label,
  required String symbol,
  required String price,
}) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        "$label : $symbol",
        style: TextStyle(
          color: Colors.white.withOpacity(.65),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        price,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

Widget _watandarInputBox({required Widget child}) {
  return Container(
    height: 58,
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xff10417A).withOpacity(.78),
          const Color(0xff082756).withOpacity(.78),
        ],
      ),
      border: Border.all(
        color: const Color(0xff2589FF).withOpacity(.92),
        width: 1.4,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xff2589FF).withOpacity(.12),
          blurRadius: 24,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: child,
  );
}

Widget _watandarRateCard({
  required String label,
  required String symbol,
  required String price,
  required bool isSelling,
}) {
  final Color borderColor = isSelling
      ? const Color(0xff28EFCA)
      : const Color(0xffFFC51E);

  final Color titleColor = isSelling
      ? const Color(0xff29F0D0)
      : const Color(0xffFFC51E);

  return Directionality(
    textDirection: TextDirection.ltr,
    child: Container(
      height: 88,
      padding: const EdgeInsets.only(top: 15, left: 8, right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isSelling
              ? [
                  const Color(0xff104E64).withOpacity(.88),
                  const Color(0xff03234F).withOpacity(.82),
                ]
              : [
                  const Color(0xff8B6F1B).withOpacity(.62),
                  const Color(0xff06254E).withOpacity(.82),
                ],
        ),
        border: Border.all(color: borderColor, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(.13),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            textDirection: TextDirection.ltr,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// FIRST ICON
              Container(
                height: 22,
                width: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: titleColor.withOpacity(.22),
                ),
                child: Icon(
                  isSelling
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: titleColor,
                  size: 17,
                ),
              ),

              const SizedBox(width: 7),

              /// SECOND LABEL
              Text(
                label,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(width: 6),

              /// THIRD CURRENCY CODE
              Text(
                symbol,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            price,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              height: 1.1,
              fontWeight: FontWeight.w900,
              letterSpacing: .2,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            symbol,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelling
                  ? const Color(0xff26EACB)
                  : const Color(0xffBFC9DC),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

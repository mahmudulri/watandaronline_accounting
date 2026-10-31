import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/dashboard_controller.dart';

import '../controllers/payments_controller.dart';

import '../global controller/languages_controller.dart';

import '../routes/routes.dart';
import '../utils/colors.dart';
import '../widgets/custom_text.dart';

class ReceiptsScreen extends StatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  State<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

LanguagesController languagesController = Get.put(LanguagesController());

class _ReceiptsScreenState extends State<ReceiptsScreen> {
  List orderStatus = [];
  String defaultValue = "";

  String secondDropDown = "";
  @override
  void initState() {
    super.initState();
    paymentsController.fetchpayments();
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Color(0xff011A52), // Status bar background color
        statusBarIconBrightness: Brightness.light, // For Android
        statusBarBrightness: Brightness.light, // For iOS
      ),
    );
  }

  final box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final dashboardController = Get.find<DashboardController>();

  final paymentsController = Get.find<PaymentsController>();

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xff010E2A),
      appBar: AppBar(
        backgroundColor: const Color(0xff010E2A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,

        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xffF0B953),
            size: 20,
          ),
        ),

        title: Text(
          languagesController.tr("PAYMENT_RECEIPT_REQUEST"),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: .3,
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,

        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                width: screenWidth,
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
                      color: Colors.blue.withOpacity(.15),
                      blurRadius: 14,
                      spreadRadius: 1,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: Column(
                    children: [
                      /// ADD RECEIPT BUTTON
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(createpaymentScreen);
                        },
                        child: Container(
                          height: 54,
                          width: screenWidth,
                          decoration: BoxDecoration(
                            color: const Color(0xffF0B953),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xffF0B953).withOpacity(.25),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_rounded,
                                color: Color(0xff010E2A),
                              ),
                              const SizedBox(width: 8),
                              KText(
                                text: languagesController.tr("ADD_NEW_RECEIPT"),
                                color: const Color(0xff010E2A),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// STATUS DROPDOWN
                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(.08),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              dropdownColor: const Color(0xff04163E),
                              icon: Container(
                                height: 32,
                                width: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(
                                    0xffF0B953,
                                  ).withOpacity(.15),
                                ),
                                child: const FaIcon(
                                  FontAwesomeIcons.chevronDown,
                                  color: Color(0xffF0B953),
                                  size: 12,
                                ),
                              ),
                              isDense: true,
                              value: defaultValue,
                              isExpanded: true,
                              style: const TextStyle(color: Colors.white),
                              items: [
                                DropdownMenuItem(
                                  value: "",
                                  child: Text(
                                    languagesController.tr("ALL"),
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.040,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                ...orderStatus.map<DropdownMenuItem<String>>((
                                  data,
                                ) {
                                  return DropdownMenuItem(
                                    value: data['value'],
                                    child: Text(
                                      data['title'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                              onChanged: (value) {},
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// SEARCH BOX
                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(.08),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                color: Colors.white.withOpacity(.55),
                                size: 22,
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: Obx(
                                  () => TextField(
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: languagesController.tr(
                                        "SEARCH",
                                      ),
                                      border: InputBorder.none,
                                      hintStyle: TextStyle(
                                        color: Colors.white.withOpacity(.45),
                                        fontSize: 15,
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

            SizedBox(height: 10),
            Expanded(
              child: Container(
                width: screenWidth,
                // color: Colors.grey,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Obx(
                    () => paymentsController.isLoading.value == false
                        ? ListView.separated(
                            physics: BouncingScrollPhysics(),
                            padding: EdgeInsets.all(0),
                            separatorBuilder: (context, index) {
                              return SizedBox(height: 10);
                            },
                            itemCount: paymentsController
                                .allpaymentslist
                                .value
                                .data!
                                .payments
                                .length,
                            itemBuilder: (context, index) {
                              final data = paymentsController
                                  .allpaymentslist
                                  .value
                                  .data!
                                  .payments[index];
                              return GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    barrierColor: Colors.black.withOpacity(.65),
                                    builder: (context) {
                                      return Dialog(
                                        backgroundColor: Colors.transparent,
                                        insetPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 18,
                                              vertical: 20,
                                            ),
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
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  .35,
                                                ),
                                                blurRadius: 22,
                                                offset: const Offset(0, 8),
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                            child: PaymentDialog(
                                              status: data.status,
                                              paymentmethod: data
                                                  .paymentMethod!
                                                  .methodName,
                                              amount: data.amount,
                                              performedByName:
                                                  data.performedByName,
                                              currency: data.currency!.code,
                                              notes: data.notes,
                                              date: data.paymentDate.toString(),
                                              image1: data.paymentImageUrl,
                                              image2: data.extraImage1Url,
                                              image3: data.extraImage2Url,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: Container(
                                  height: 270,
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
                                      width: 1,
                                      color: data.status.toString() == "pending"
                                          ? const Color(
                                              0xffF0B953,
                                            ).withOpacity(.35)
                                          : data.status.toString() ==
                                                "completed"
                                          ? const Color(
                                              0xff39D98A,
                                            ).withOpacity(.35)
                                          : const Color(
                                              0xffFF5C5C,
                                            ).withOpacity(.35),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(.15),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color:
                                              data.status.toString() ==
                                                  "pending"
                                              ? const Color(
                                                  0xffF0B953,
                                                ).withOpacity(.12)
                                              : data.status.toString() ==
                                                    "completed"
                                              ? const Color(
                                                  0xff39D98A,
                                                ).withOpacity(.12)
                                              : const Color(
                                                  0xffFF5C5C,
                                                ).withOpacity(.12),
                                          borderRadius: const BorderRadius.only(
                                            topRight: Radius.circular(21),
                                            topLeft: Radius.circular(21),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                languagesController.tr(
                                                  "AMOUNT",
                                                ),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                data.amount.toString(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                data.currency!.symbol
                                                    .toString(),
                                                style: const TextStyle(
                                                  color: Color(0xffF0B953),
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      Expanded(
                                        flex: 4,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          child: Column(
                                            children: [
                                              _premiumPaymentRow(
                                                title: languagesController.tr(
                                                  "PAYMENT_METHOD",
                                                ),
                                                value: data
                                                    .paymentMethod!
                                                    .methodName
                                                    .toString(),
                                              ),
                                              _premiumPaymentRow(
                                                title: languagesController.tr(
                                                  "PERFORMED_BY",
                                                ),
                                                value: data.performedByName
                                                    .toString(),
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    languagesController.tr(
                                                      "NOTES",
                                                    ),
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withOpacity(.65),
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Text(
                                                      data.notes.toString(),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      textAlign:
                                                          TextAlign.right,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 5),
                                              Row(
                                                children: [
                                                  Text(
                                                    languagesController.tr(
                                                      "STATUS",
                                                    ),
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withOpacity(.65),
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                      color:
                                                          data.status
                                                                  .toString() ==
                                                              "pending"
                                                          ? const Color(
                                                              0xffF0B953,
                                                            ).withOpacity(.14)
                                                          : data.status
                                                                    .toString() ==
                                                                "completed"
                                                          ? const Color(
                                                              0xff39D98A,
                                                            ).withOpacity(.14)
                                                          : const Color(
                                                              0xffFF5C5C,
                                                            ).withOpacity(.14),
                                                      border: Border.all(
                                                        color:
                                                            data.status
                                                                    .toString() ==
                                                                "pending"
                                                            ? const Color(
                                                                0xffF0B953,
                                                              ).withOpacity(.25)
                                                            : data.status
                                                                      .toString() ==
                                                                  "completed"
                                                            ? const Color(
                                                                0xff39D98A,
                                                              ).withOpacity(.25)
                                                            : const Color(
                                                                0xffFF5C5C,
                                                              ).withOpacity(
                                                                .25,
                                                              ),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      data.status.toString(),
                                                      style: TextStyle(
                                                        color:
                                                            data.status
                                                                    .toString() ==
                                                                "pending"
                                                            ? const Color(
                                                                0xffF0B953,
                                                              )
                                                            : data.status
                                                                      .toString() ==
                                                                  "completed"
                                                            ? const Color(
                                                                0xff39D98A,
                                                              )
                                                            : const Color(
                                                                0xffFF5C5C,
                                                              ),
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 5),
                                              _premiumPaymentRow(
                                                title: languagesController.tr(
                                                  "DATE",
                                                ),
                                                value: DateFormat('dd MMM yyyy')
                                                    .format(
                                                      DateTime.parse(
                                                        data.paymentDate
                                                            .toString(),
                                                      ),
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      Expanded(
                                        flex: 2,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: ListView(
                                            scrollDirection: Axis.horizontal,
                                            children: [
                                              _premiumReceiptImage(
                                                imageUrl: data.paymentImageUrl,
                                              ),
                                              const SizedBox(width: 6),
                                              _premiumReceiptImage(
                                                imageUrl: data.extraImage1Url,
                                              ),
                                              const SizedBox(width: 6),
                                              _premiumReceiptImage(
                                                imageUrl: data.extraImage2Url,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 6),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentDialog extends StatelessWidget {
  PaymentDialog({
    super.key,
    this.status,
    this.paymentmethod,
    this.amount,
    this.performedByName,
    this.notes,
    this.currency,
    this.date,
    this.image1,
    this.image2,
    this.image3,
  });

  String? status;
  String? paymentmethod;
  String? amount;
  String? performedByName;
  String? notes;
  String? currency;
  String? date;
  String? image1;
  String? image2;
  String? image3;

  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    return Container(
      height: 500,
      width: screenWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Container(
              height: 420,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  width: 1,
                  color: status.toString() == "pending"
                      ? Color(0xffFFC107)
                      : status.toString() == "completed"
                      ? Colors.green
                      : Color(0xffFF4842),
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 60,
                        width: 60,
                        padding: const EdgeInsets.all(5.0),
                        child: Image.asset(
                          status.toString() == "pending"
                              ? "assets/icons/pending.png"
                              : status.toString() == "completed"
                              ? "assets/icons/success.png"
                              : "assets/icons/reject.png",
                          height: 60,
                        ),
                      ),
                      Text(
                        status.toString() == "pending"
                            ? languagesController.tr("PENDING")
                            : status.toString() == "completed"
                            ? languagesController.tr("CONFIRMED")
                            : languagesController.tr("REJECTED"),
                        style: TextStyle(
                          color: status.toString() == "pending"
                              ? Color(0xffFFC107)
                              : status.toString() == "completed"
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        height: 80,
                        width: screenWidth,
                        // color: Colors.red,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            Container(
                              width: 120,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    (image1 == null ||
                                        image1.toString().isEmpty)
                                    ? Image.asset(
                                        'assets/icons/no_image.png', // ✅ your local fallback image
                                        fit: BoxFit.contain,
                                      )
                                    : Image.network(
                                        image1.toString(),
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Image.asset(
                                            'assets/icons/no_image.png', // ✅ fallback asset image
                                            fit: BoxFit.contain,
                                          );
                                        },
                                      ),
                              ),
                            ),
                            SizedBox(width: 5),
                            Container(
                              width: 120,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    (image2 == null ||
                                        image2.toString().isEmpty)
                                    ? Image.asset(
                                        'assets/icons/no_image.png', // ✅ your local fallback image
                                        fit: BoxFit.contain,
                                      )
                                    : Image.network(
                                        image2.toString(),
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Image.asset(
                                            'assets/icons/no_image.png', // ✅ fallback asset image
                                            fit: BoxFit.contain,
                                          );
                                        },
                                      ),
                              ),
                            ),
                            SizedBox(width: 5),
                            Container(
                              width: 120,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    (image3 == null ||
                                        image3.toString().isEmpty)
                                    ? Image.asset(
                                        'assets/icons/no_image.png', // ✅ your local fallback image
                                        fit: BoxFit.contain,
                                      )
                                    : Image.network(
                                        image3.toString(),
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Image.asset(
                                            'assets/icons/no_image.png', // ✅ fallback asset image
                                            fit: BoxFit.contain,
                                          );
                                        },
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            languagesController.tr("PAYMENT_METHOD"),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            paymentmethod.toString(),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            languagesController.tr("AMOUNT"),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                          Spacer(),
                          Text(
                            amount.toString(),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            currency.toString(),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            languagesController.tr("PERFORMED_BY"),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            performedByName.toString(),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            languagesController.tr("NOTES"),
                            style: TextStyle(
                              color: Color(0xff637381),
                              fontSize: 15,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              notes.toString(),
                              style: TextStyle(
                                color: Color(0xff637381),
                                fontSize: 15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Container(
                        height: 50,
                        width: screenWidth,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            width: 1,
                            color: status.toString() == "pending"
                                ? Color(0xffFFC107)
                                : status.toString() == "completed"
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("DATE"),
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy',
                                ).format(DateTime.parse(date.toString())),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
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
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                height: 45,
                width: screenWidth,
                decoration: BoxDecoration(
                  border: Border.all(width: 1, color: Colors.grey.shade600),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    languagesController.tr("CLOSE"),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _premiumPaymentRow({required String title, required String value}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(.65),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(
          width: 140,
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _premiumReceiptImage({required dynamic imageUrl}) {
  final String url = imageUrl?.toString() ?? '';

  return Container(
    width: 120,
    height: 90,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.05),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.white.withOpacity(.08)),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: url.isEmpty
          ? Image.asset('assets/icons/no_image.png', fit: BoxFit.contain)
          : Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/icons/no_image.png',
                  fit: BoxFit.contain,
                );
              },
            ),
    ),
  );
}

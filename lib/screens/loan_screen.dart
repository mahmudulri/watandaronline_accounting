import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/dashboard_controller.dart';
import '../controllers/loanlist_controller.dart';
import '../controllers/payments_controller.dart';
import '../controllers/request_loan_controller.dart';

import '../global controller/languages_controller.dart';

import '../utils/colors.dart';
import '../widgets/custom_text.dart';
import 'create_payments_screen.dart';

class RequestLoanScreen extends StatefulWidget {
  const RequestLoanScreen({super.key});

  @override
  State<RequestLoanScreen> createState() => _RequestLoanScreenState();
}

LanguagesController languagesController = Get.put(LanguagesController());

class _RequestLoanScreenState extends State<RequestLoanScreen> {
  List orderStatus = [];
  String defaultValue = "";

  String secondDropDown = "";
  @override
  void initState() {
    super.initState();

    loanlistController.fetchLoan();
  }

  final box = GetStorage();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final dashboardController = Get.find<DashboardController>();

  LoanlistController loanlistController = Get.put(LoanlistController());
  RequestLoanController requestLoanController = Get.put(
    RequestLoanController(),
  );

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: const Color(0xff010E2A),
        appBar: AppBar(
          backgroundColor: const Color(0xff010E2A),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,

          leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xffF0B953),
              size: 20,
            ),
          ),

          title: Text(
            languagesController.tr("REQUES_LOAN_BALANCE"),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: .3,
            ),
          ),
        ),
        resizeToAvoidBottomInset: false,
        key: _scaffoldKey,
        body: Container(
          height: screenHeight,
          width: screenWidth,
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    barrierColor: Colors.black.withOpacity(.65),
                    builder: (context) {
                      return Dialog(
                        backgroundColor: Colors.transparent,
                        insetPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xff0B2A66), Color(0xff04163E)],
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(.08),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                languagesController.tr("ENTER_LOAN_AMOUNT"),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              const SizedBox(height: 18),

                              Container(
                                height: 58,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  color: Colors.white.withOpacity(.04),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(.08),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: requestLoanController
                                              .amountController,
                                          keyboardType: TextInputType.number,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            hintText: languagesController.tr(
                                              "ENTER_AMOUNT",
                                            ),
                                            hintStyle: TextStyle(
                                              color: Colors.white.withOpacity(
                                                .45,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      Text(
                                        box.read("currency_code"),
                                        style: const TextStyle(
                                          color: Color(0xffF0B953),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context);
                                      },
                                      child: Container(
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(.06),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                          ),
                                        ),
                                        child: Center(
                                          child: KText(
                                            text: languagesController.tr(
                                              "CANCEL",
                                            ),
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        if (requestLoanController
                                            .amountController
                                            .text
                                            .isNotEmpty) {
                                          requestLoanController.requestloan();
                                        } else {
                                          Fluttertoast.showToast(
                                            msg: languagesController.tr(
                                              "FILL_DATA_CORRECTLY",
                                            ),
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.TOP,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.red,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                        }
                                      },
                                      child: Container(
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF0B953),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(
                                                0xffF0B953,
                                              ).withOpacity(.25),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Obx(
                                            () => KText(
                                              text:
                                                  requestLoanController
                                                          .isLoading
                                                          .value ==
                                                      false
                                                  ? languagesController.tr(
                                                      "SUBMIT",
                                                    )
                                                  : languagesController.tr(
                                                      "PLEASE_WAIT",
                                                    ),
                                              color: const Color(0xff010E2A),
                                              fontWeight: FontWeight.bold,
                                            ),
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
                      );
                    },
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Container(
                    height: 55,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      color: const Color(0xffF0B953),
                      borderRadius: BorderRadius.circular(18),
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
                        const Icon(Icons.add_rounded, color: Color(0xff010E2A)),
                        const SizedBox(width: 8),
                        KText(
                          text: languagesController.tr("ADD_NEW_REQUEST"),
                          color: const Color(0xff010E2A),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
                      () => loanlistController.isLoading.value == false
                          ? ListView.separated(
                              physics: BouncingScrollPhysics(),
                              padding: EdgeInsets.all(0),
                              separatorBuilder: (context, index) {
                                return SizedBox(height: 10);
                              },
                              itemCount: loanlistController
                                  .allloanlist
                                  .value
                                  .data!
                                  .balances!
                                  .data!
                                  .length,
                              itemBuilder: (context, index) {
                                final data = loanlistController
                                    .allloanlist
                                    .value
                                    .data!
                                    .balances!
                                    .data![index];
                                return Container(
                                  height: 190,
                                  width: screenWidth,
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
                                              KText(
                                                text: languagesController.tr(
                                                  "AMOUNT",
                                                ),
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              const Spacer(),
                                              KText(
                                                text: data.amount.toString(),
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                              ),
                                              const SizedBox(width: 4),
                                              KText(
                                                text: data.currency!.symbol
                                                    .toString(),
                                                color: const Color(0xffF0B953),
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 9,
                                          ),
                                          child: Column(
                                            children: [
                                              _premiumLoanRow(
                                                title: languagesController.tr(
                                                  "TRANSACTION_TYPE",
                                                ),
                                                value: data.transactionType
                                                    .toString(),
                                              ),

                                              _premiumLoanRow(
                                                title: languagesController.tr(
                                                  "REMAINING_BALANCE",
                                                ),
                                                value:
                                                    "${data.remainingBalance.toString()} ${data.currency!.code.toString()}",
                                              ),

                                              _premiumLoanRow(
                                                title: languagesController.tr(
                                                  "NOTES",
                                                ),
                                                value: data.description
                                                    .toString(),
                                              ),

                                              Row(
                                                children: [
                                                  KText(
                                                    text: languagesController
                                                        .tr("STATUS"),
                                                    color: Colors.white
                                                        .withOpacity(.65),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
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
                                                    child: KText(
                                                      text:
                                                          data.status
                                                                  .toString() ==
                                                              "pending"
                                                          ? languagesController
                                                                .tr("PENDING")
                                                          : data.status
                                                                    .toString() ==
                                                                "completed"
                                                          ? languagesController
                                                                .tr("COMPLETED")
                                                          : languagesController
                                                                .tr(
                                                                  "ROLLBACKED",
                                                                ),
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
                                                ],
                                              ),

                                              const SizedBox(height: 5),

                                              _premiumLoanRow(
                                                title: languagesController.tr(
                                                  "DATE",
                                                ),
                                                value: DateFormat('dd MMM yyyy')
                                                    .format(
                                                      DateTime.parse(
                                                        data.createdAt
                                                            .toString(),
                                                      ),
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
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
                              ? "assets/icons/successful.png"
                              : "assets/icons/rejected.png",
                          height: 60,
                        ),
                      ),
                      Text(
                        status.toString() == "pending"
                            ? languagesController.tr("PENDING")
                            : status.toString() == "completed"
                            ? languagesController.tr("COMPLETED")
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

Widget _premiumLoanRow({required String title, required String value}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: KText(
            text: title,
            color: Colors.white.withOpacity(.65),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          flex: 4,
          child: Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,

              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    ),
  );
}

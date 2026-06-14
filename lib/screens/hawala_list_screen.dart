import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/hawala_cancel_controller.dart';
import '../controllers/hawala_list_controller.dart';
import '../global controller/languages_controller.dart';
import '../helpers/capture_image_helper.dart';
import '../helpers/share_image_helper.dart';
import '../utils/colors.dart';
import 'create_hawala_screen.dart';

class HawalaListScreen extends StatefulWidget {
  HawalaListScreen({super.key});

  @override
  State<HawalaListScreen> createState() => _HawalaListScreenState();
}

class _HawalaListScreenState extends State<HawalaListScreen> {
  final box = GetStorage();

  HawalaListController hawalalistController = Get.put(HawalaListController());

  LanguagesController languagesController = Get.put(LanguagesController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    hawalalistController.fetchhawala();
  }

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
            languagesController.tr("HAWALA_ORDER_LIST"),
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
          color: Color(0xff010E2A),

          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                SizedBox(height: 7),
                Container(
                  height: 58,
                  width: screenWidth,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Container(
                          height: 58,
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
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search_rounded,
                                  color: Colors.white.withOpacity(.55),
                                  size: 22,
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: TextField(
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      hintText: languagesController.tr(
                                        "SEARCH",
                                      ),
                                      hintStyle: TextStyle(
                                        color: Colors.white.withOpacity(.45),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        flex: 4,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HawalaScreen(),
                              ),
                            );
                          },
                          child: Container(
                            height: 58,
                            decoration: BoxDecoration(
                              color: const Color(0xffF0B953),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xffF0B953,
                                  ).withOpacity(.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                languagesController.tr("NEW_ORDER"),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xff010E2A),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10),
                Expanded(
                  child: Obx(
                    () => hawalalistController.isLoading.value == false
                        ? ListView.separated(
                            physics: BouncingScrollPhysics(),
                            separatorBuilder: (context, index) {
                              return SizedBox(height: 5);
                            },
                            itemCount: hawalalistController
                                .allhawalalist
                                .value
                                .data!
                                .orders!
                                .length,
                            itemBuilder: (context, index) {
                              final data = hawalalistController
                                  .allhawalalist
                                  .value
                                  .data!
                                  .orders![index];
                              return GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            17,
                                          ),
                                        ),
                                        contentPadding: EdgeInsets.all(0),
                                        content: HawalaDetailsDialog(
                                          id: data.id.toString(),
                                          hawalaNumber: data.hawalaNumber,
                                          status: data.status,
                                          branchID: data.hawalaBranchId,
                                          senderName: data.senderName,
                                          receiverName: data.receiverName,
                                          fatherName: data.receiverFatherName,
                                          idcardnumber:
                                              data.receiverIdCardNumber,
                                          amount: data.hawalaAmount,
                                          hawalacurrencyRate:
                                              data.hawalaAmountCurrencyRate,
                                          hawalacurrencyCode:
                                              data.hawalaAmountCurrencyCode,
                                          resellercurrencyCode:
                                              data.resellerPreferedCurrencyCode,
                                          resellCurrencyRate:
                                              data.resellerPreferedCurrencyRate,
                                          paidbysender: data
                                              .commissionPaidBySender
                                              .toString(),
                                          paidbyreceiver: data
                                              .commissionPaidByReceiver
                                              .toString(),
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: Container(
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
                                                "confirmed"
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color:
                                              data.status.toString() ==
                                                  "pending"
                                              ? const Color(
                                                  0xffF0B953,
                                                ).withOpacity(.12)
                                              : data.status.toString() ==
                                                    "confirmed"
                                              ? const Color(
                                                  0xff39D98A,
                                                ).withOpacity(.12)
                                              : const Color(
                                                  0xffFF5C5C,
                                                ).withOpacity(.12),
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(21),
                                            topRight: Radius.circular(21),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  "${languagesController.tr("HAWALA_NUMBER")} - ${data.hawalaNumber}",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),

                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  color:
                                                      data.status.toString() ==
                                                          "pending"
                                                      ? const Color(
                                                          0xffF0B953,
                                                        ).withOpacity(.14)
                                                      : data.status
                                                                .toString() ==
                                                            "confirmed"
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
                                                          )
                                                        : data.status
                                                                  .toString() ==
                                                              "confirmed"
                                                        ? const Color(
                                                            0xff39D98A,
                                                          )
                                                        : const Color(
                                                            0xffFF5C5C,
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
                                                              "confirmed"
                                                        ? const Color(
                                                            0xff39D98A,
                                                          )
                                                        : const Color(
                                                            0xffFF5C5C,
                                                          ),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          children: [
                                            _hawalaInfoRow(
                                              title: languagesController.tr(
                                                "SENDER_NAME",
                                              ),
                                              value: data.senderName.toString(),
                                            ),

                                            _hawalaInfoRow(
                                              title: languagesController.tr(
                                                "RECEIVER_NAME",
                                              ),
                                              value: data.receiverName
                                                  .toString(),
                                            ),

                                            _hawalaInfoRow(
                                              title: languagesController.tr(
                                                "HAWALA_AMOUNT",
                                              ),
                                              value: data.hawalaAmount
                                                  .toString(),
                                              valueColor: const Color(
                                                0xffF0B953,
                                              ),
                                              isBold: true,
                                            ),

                                            _hawalaInfoRow(
                                              title: languagesController.tr(
                                                "PAYABLE_AMOUNT",
                                              ),
                                              value: data
                                                  .hawalaAmountCurrencyRate
                                                  .toString(),
                                              valueColor: Colors.white,
                                            ),
                                          ],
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
    );
  }
}

class HawalaDetailsDialog extends StatelessWidget {
  HawalaDetailsDialog({
    super.key,
    this.id,
    this.hawalaNumber,
    this.status,
    this.branchID,
    this.senderName,
    this.receiverName,
    this.fatherName,
    this.idcardnumber,
    this.amount,
    this.hawalacurrencyRate,
    this.hawalacurrencyCode,
    this.resellercurrencyCode,
    this.resellCurrencyRate,
    this.paidbysender,
    this.paidbyreceiver,
  });
  String? id;
  String? hawalaNumber;
  String? status;
  String? branchID;
  String? senderName;
  String? receiverName;
  String? fatherName;
  String? idcardnumber;
  String? amount;
  String? hawalacurrencyRate;
  String? hawalacurrencyCode;
  String? resellercurrencyCode;
  String? resellCurrencyRate;
  String? paidbysender;
  String? paidbyreceiver;

  LanguagesController languagesController = Get.put(LanguagesController());

  final box = GetStorage();

  CancelHawalaController cancelHawalaController = Get.put(
    CancelHawalaController(),
  );

  RxBool isopen = true.obs;

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    return Container(
      height: 630,
      width: screenWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Padding(
        padding: EdgeInsets.all(10.0),
        child: SizedBox(
          child: Column(
            children: [
              RepaintBoundary(
                key: catpureKey,
                child: RepaintBoundary(
                  key: shareKey,
                  child: Container(
                    width: screenWidth,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        width: 1,
                        color: status.toString() == "pending"
                            ? Color(0xffFFC107)
                            : status.toString() == "confirmed"
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Container(
                            height: 60,
                            width: 60,
                            padding: const EdgeInsets.all(5.0),
                            child: Image.asset(
                              status.toString() == "pending"
                                  ? "assets/icons/pending.png"
                                  : status.toString() == "confirmed"
                                  ? "assets/icons/successful.png"
                                  : "assets/icons/rejected.png",
                              height: 60,
                            ),
                          ),
                          Text(
                            status.toString() == "pending"
                                ? languagesController.tr("PENDING")
                                : status.toString() == "confirmed"
                                ? languagesController.tr("CONFIRMED")
                                : languagesController.tr("REJECTED"),
                            style: TextStyle(
                              color: status.toString() == "pending"
                                  ? Color(0xffFFC107)
                                  : status.toString() == "confirmed"
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("HAWALA_NUMBER"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                hawalaNumber.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("HAWALA_AMOUNT"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                amount.toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("SENDER_NAME"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                senderName.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("RECEIVER_NAME"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                receiverName.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  languagesController.tr(
                                    "RECEIVER_ID_CARD_NUMBER",
                                  ),
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                              Text(
                                idcardnumber.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("RECEIVER_FATHERS_NAME"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                fatherName.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("HAWALA_CURRENCY_RATE"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                hawalacurrencyRate.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("HAWALA_CURRENCY_CODE"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                hawalacurrencyCode.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr(
                                  "RESELLER_CURRENCY_RATE",
                                ),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                resellCurrencyRate.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr(
                                  "RESELLER_CURRENCY_CODE",
                                ),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                resellercurrencyCode.toString(),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagesController.tr("COMMISSION_PAID_BY"),
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                paidbysender.toString() == "true"
                                    ? languagesController.tr("SENDER")
                                    : languagesController.tr("RECEIVER"),
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8),
              Container(
                height: 40,
                width: screenWidth,
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: GestureDetector(
                        onTap: () async {
                          capturePng();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 1,
                              color: AppColors.defaultColor,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              languagesController.tr("SAVE_TO_GALLERY"),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.defaultColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: GestureDetector(
                        onTap: () async {
                          captureImageFromWidgetAsFile(shareKey);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.defaultColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              languagesController.tr("SHARE"),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8),
              Obx(
                () => isopen.value
                    ? Visibility(
                        visible: status.toString() == "pending",
                        child: GestureDetector(
                          onTap: () {
                            isopen.value = false; // This will trigger rebuild
                          },
                          child: Container(
                            height: 45,
                            width: screenWidth,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                languagesController.tr("CANCEL_ORDER"),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : Container(
                        height: 45,
                        width: screenWidth,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: GestureDetector(
                                onTap: () {
                                  isopen.value =
                                      true; // Go back to cancel button
                                  // Navigator.pop(context);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      languagesController.tr("NO"),
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              flex: 1,
                              child: GestureDetector(
                                onTap: () {
                                  cancelHawalaController.cancelnow(id);
                                  print(id.toString());
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      languagesController.tr("YES"),
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  height: 40,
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
              SizedBox(height: 5),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _hawalaInfoRow({
  required String title,
  required String value,
  Color valueColor = Colors.white,
  bool isBold = false,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(.65),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Expanded(
          flex: 4,
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../controllers/language_controller.dart';
import '../controllers/time_zone_controller.dart';
import '../global controller/languages_controller.dart';
import '../helpers/capture_image_helper.dart';
import '../helpers/language_helper.dart';
import '../helpers/localtime_helper.dart';
import '../helpers/share_image_helper.dart';

class NeworderdetailsScreen extends StatefulWidget {
  NeworderdetailsScreen({
    super.key,
    this.createDate,
    this.status,
    this.rejectReason,
    this.companyName,
    this.bundleTitle,
    this.rechargebleAccount,
    this.validityType,
    this.sellingPrice,
    this.buyingPrice,
    this.orderID,
    this.resellerName,
    this.resellerPhone,
    this.companyLogo,
    this.amount,
  });
  String? createDate;
  String? status;
  String? rejectReason;
  String? companyName;
  String? bundleTitle;
  String? rechargebleAccount;
  String? validityType;
  String? sellingPrice;
  String? buyingPrice;
  String? orderID;
  String? resellerName;
  String? resellerPhone;
  String? companyLogo;
  String? amount;
  @override
  State<NeworderdetailsScreen> createState() => _NeworderdetailsScreenState();
}

class _NeworderdetailsScreenState extends State<NeworderdetailsScreen> {
  final TimeZoneController timeZoneController = Get.put(TimeZoneController());

  final languagesController = Get.find<LanguagesController>();

  bool showSelling = true;
  bool showBuying = false;

  final box = GetStorage();
  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;

    final bool hasValidity = widget.validityType?.isNotEmpty == true;
    final bool isCustomOrder = !hasValidity;
    return Scaffold(
      backgroundColor: Colors.grey[700],
      body: Container(
        decoration: BoxDecoration(color: Color(0xff010E2A)),
        height: screenHeight,
        width: screenWidth,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: ListView(
              children: [
                SizedBox(height: 10),

                RepaintBoundary(
                  key: catpureKey,
                  child: RepaintBoundary(
                    key: shareKey,
                    child: Container(
                      width: screenWidth,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xff010B20),
                            Color(0xff061943),
                            Color(0xff022C86),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(.25),
                            blurRadius: 26,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          /// TOP SUCCESS CARD
                          GestureDetector(
                            onTap: () {
                              print(widget.validityType.toString());
                            },
                            child: Container(
                              height: 100,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xff041941).withOpacity(.78),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(
                                    0xff1A79FF,
                                  ).withOpacity(.65),
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xff006BFF,
                                    ).withOpacity(.16),
                                    blurRadius: 18,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  /// LEFT LOGO
                                  // Expanded(
                                  //   child: Column(
                                  //     mainAxisAlignment: MainAxisAlignment.center,
                                  //     crossAxisAlignment:
                                  //         CrossAxisAlignment.center,
                                  //     children: [
                                  //       Image.asset(
                                  //         "assets/icons/logo.png",
                                  //         height: 50,
                                  //       ),
                                  //     ],
                                  //   ),
                                  // ),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          height: 55,
                                          width: 55,
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            gradient: const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xff082B58),
                                                Color(0xff041A36),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: const Color(0xff008CFF),
                                              width: 1.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(
                                                  0xff008CFF,
                                                ).withOpacity(.6),
                                                blurRadius: 16,
                                                spreadRadius: 1,
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.asset(
                                              "assets/icons/transwatan.png",
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  /// CENTER STATUS
                                  SizedBox(
                                    width: 90,
                                    child: _topHeaderItem(
                                      imageArea: _statusCircle(),
                                      title: widget.status.toString() == "0"
                                          ? languagesController.tr("PENDING")
                                          : widget.status.toString() == "1"
                                          ? languagesController.tr("SUCCESS")
                                          : languagesController.tr("REJECTED"),
                                      titleColor:
                                          widget.status.toString() == "0"
                                          ? Colors.orange
                                          : widget.status.toString() == "1"
                                          ? const Color(0xff39EF76)
                                          : Colors.red,
                                      isStatusText: true,
                                    ),
                                  ),

                                  /// RIGHT COMPANY LOGO
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          height: 55,
                                          width: 55,
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            gradient: const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xff082B58),
                                                Color(0xff041A36),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: const Color(0xff008CFF),
                                              width: 1.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(
                                                  0xff008CFF,
                                                ).withOpacity(.6),
                                                blurRadius: 16,
                                                spreadRadius: 1,
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.network(
                                              widget.companyLogo.toString(),
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                        // Container(
                                        //   height: 50,
                                        //   width: 50,
                                        //   decoration: BoxDecoration(
                                        //     color: Colors.white.withOpacity(.08),
                                        //     border: Border.all(
                                        //       color: Colors.white.withOpacity(
                                        //         .15,
                                        //       ),
                                        //     ),
                                        //   ),
                                        //   child: Image.network(
                                        //     widget.companyLogo.toString(),
                                        //     fit: BoxFit.cover,
                                        //     errorBuilder:
                                        //         (context, error, stackTrace) {
                                        //           return const Icon(
                                        //             Icons.business,
                                        //             color: Colors.white,
                                        //             size: 22,
                                        //           );
                                        //         },
                                        //   ),
                                        // ),

                                        // const SizedBox(height: 10),

                                        // Text(
                                        //   widget.companyName ?? "",
                                        //   maxLines: 2,
                                        //   overflow: TextOverflow.ellipsis,
                                        //   style: const TextStyle(
                                        //     color: Colors.yellow,
                                        //     fontSize: 10,
                                        //     height: 1.2,
                                        //     fontWeight: FontWeight.w700,
                                        //     letterSpacing: .2,
                                        //   ),
                                        // ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          /// ORDER INFO CARD
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xff041941).withOpacity(.78),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xff1A79FF).withOpacity(.65),
                                width: 1.4,
                              ),
                            ),
                            child: Column(
                              children: [
                                _receiptRow(
                                  title: widget.validityType?.isNotEmpty == true
                                      ? languagesController.tr("TITLE")
                                      : languagesController.tr("AMOUNT"),
                                  value: widget.validityType?.isNotEmpty == true
                                      ? (widget.bundleTitle ?? "")
                                      : (widget.bundleTitle ?? ""),
                                  icon: Icons.language_rounded,
                                ),

                                Visibility(
                                  visible:
                                      widget.validityType?.isNotEmpty == true,
                                  child: _receiptDivider(),
                                ),

                                Visibility(
                                  visible:
                                      widget.validityType?.isNotEmpty == true,
                                  child: _receiptRow(
                                    title: languagesController.tr("VALIDITY"),
                                    value: widget.validityType == "yearly"
                                        ? languagesController.tr("YEARLY")
                                        : widget.validityType == "unlimited"
                                        ? languagesController.tr("UNLIMITED")
                                        : widget.validityType == "monthly"
                                        ? languagesController.tr("MONTHLY")
                                        : widget.validityType == "weekly"
                                        ? languagesController.tr("WEEKLY")
                                        : widget.validityType == "daily"
                                        ? languagesController.tr("DAILY")
                                        : widget.validityType == "hourly"
                                        ? languagesController.tr("HOURLY")
                                        : widget.validityType == "nightly"
                                        ? languagesController.tr("NIGHTLY")
                                        : languagesController.tr("CREDIT"),
                                    icon: Icons.bookmark_border_rounded,
                                  ),
                                ),

                                _receiptDivider(),

                                _receiptRow(
                                  title: languagesController.tr("ORDER_ID"),
                                  value: "WO#- ${widget.orderID}",
                                  icon: Icons.receipt_long_rounded,
                                ),
                                _receiptDivider(),

                                _receiptRow(
                                  title: languagesController.tr("DATE"),
                                  value: convertToDate(
                                    widget.createDate.toString(),
                                  ),
                                  icon: Icons.calendar_month_outlined,
                                ),
                                _receiptDivider(),

                                _receiptRow(
                                  title: languagesController.tr("TIME"),
                                  value: convertToLocalTime(
                                    widget.createDate.toString(),
                                  ),
                                  icon: Icons.access_time_rounded,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          /// CUSTOMER INFO CARD
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xff041941).withOpacity(.78),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xff1A79FF).withOpacity(.65),
                                width: 1.4,
                              ),
                            ),
                            child: Column(
                              children: [
                                _receiptRow(
                                  title: languagesController.tr("PHONE_NUMBER"),
                                  value: widget.rechargebleAccount.toString(),
                                  icon: Icons.phone_rounded,
                                ),
                                const SizedBox(height: 14),

                                _receiptRow(
                                  title: languagesController.tr("SELLER"),
                                  value: widget.resellerName.toString(),

                                  icon: Icons.person_outline_rounded,
                                ),

                                Visibility(
                                  visible: showBuying,
                                  child: Column(
                                    children: [
                                      const SizedBox(height: 14),
                                      _receiptRow(
                                        title: languagesController.tr(
                                          "BUYING_PRICE",
                                        ),
                                        value:
                                            "${box.read("currency_code")} ${NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 2).format(double.tryParse(widget.buyingPrice.toString()) ?? 0)}",
                                        icon: Icons.shopping_bag_outlined,
                                      ),
                                    ],
                                  ),
                                ),

                                Visibility(
                                  visible: showSelling,
                                  child: Column(
                                    children: [
                                      const SizedBox(height: 14),
                                      _receiptRow(
                                        title: languagesController.tr(
                                          "SELLING_PRICE",
                                        ),
                                        value:
                                            "${box.read("currency_code")} ${NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 2).format(double.tryParse(widget.sellingPrice.toString()) ?? 0)}",
                                        icon: Icons.sell_outlined,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Visibility(
                            visible: widget.status.toString() == "2",
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                widget.rejectReason.toString(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: "Iranyekanregular",
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 5),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xff041941).withOpacity(.78),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xff1A79FF).withOpacity(.65),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff006BFF).withOpacity(.18),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  showSelling = !showSelling;
                                });
                              },
                              child: _priceVisibilityItem(
                                title: languagesController.tr("SELLING_PRICE"),
                                isVisible: showSelling,
                              ),
                            ),
                          ),

                          const SizedBox(width: 18),

                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  showBuying = !showBuying;
                                });
                              },
                              child: _priceVisibilityItem(
                                title: languagesController.tr("BUYING_PRICE"),
                                isVisible: showBuying,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                capturePng();
                              },
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xff0A84FF),
                                    width: 1.5,
                                  ),
                                  color: const Color(
                                    0xff031F4D,
                                  ).withOpacity(.65),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xff0A84FF,
                                      ).withOpacity(.18),
                                      blurRadius: 14,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,

                                  children: [
                                    const Icon(
                                      Icons.download_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        languagesController.tr("SAVE_AS_IMAGE"),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: "Iranyekanregular",
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                captureImageFromWidgetAsFile(shareKey);
                              },
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xff009AFF),
                                      Color(0xff003DC4),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: const Color(0xff12B7FF),
                                    width: 1.3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xff0A84FF,
                                      ).withOpacity(.35),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,

                                  children: [
                                    const Icon(
                                      Icons.share_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      languagesController.tr("SHARE"),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontFamily: "Iranyekanregular",
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 50,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xffFFE24D), Color(0xffF4B600)],
                            ),
                            border: Border.all(
                              color: Color(0xffFFF05D),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xffFFD628).withOpacity(.35),
                                blurRadius: 15,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              languagesController.tr("CLOSE"),
                              style: const TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                                fontFamily: "Iranyekanregular",
                              ),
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
        ),
      ),
    );
  }

  Widget _statusCircle() {
    final String status = widget.status.toString();

    final bool isPending = status == "0";
    final bool isSuccess = status == "1";

    final Color mainColor = isPending
        ? Colors.orange
        : isSuccess
        ? const Color(0xff39EF76)
        : Colors.red;

    return Container(
      height: 52,
      width: 52,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: mainColor.withOpacity(.20),
        border: Border.all(color: mainColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: mainColor.withOpacity(.38),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isPending
                ? [Colors.orange.shade300, Colors.orange.shade700]
                : isSuccess
                ? [const Color(0xff63FF92), const Color(0xff08A847)]
                : [Colors.red.shade300, Colors.red.shade700],
          ),
        ),
        child: Icon(
          isPending
              ? Icons.pending_rounded
              : isSuccess
              ? Icons.check_rounded
              : Icons.close_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

final box = GetStorage();

Widget _receiptRow({
  required String title,
  required String value,
  required IconData icon,
}) {
  return Row(
    children: [
      Icon(icon, color: const Color(0xff0A84FF), size: 24),

      const SizedBox(width: 10),

      Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(.62),
          fontSize: 13,
          fontWeight: FontWeight.w600,
          // fontFamily: "Iranyekanregular",
        ),
      ),

      // direction
      Expanded(
        child: Text(
          value,
          textAlign: box.read("direction") == "rtl"
              ? TextAlign.left
              : TextAlign.right,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            // fontFamily: "Iranyekanregular",
          ),
        ),
      ),
    ],
  );
}

Widget _receiptDivider() {
  return Container(
    height: 1,
    margin: const EdgeInsets.symmetric(vertical: 12),
    color: Colors.white.withOpacity(.09),
  );
}

Widget _priceVisibilityItem({required String title, required bool isVisible}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,

    children: [
      Icon(
        isVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
        color: Colors.white,
        size: 20,
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            fontFamily: "Iranyekanregular",
          ),
        ),
      ),
    ],
  );
}

Widget _topHeaderItem({
  required Widget imageArea,
  required String title,
  required Color titleColor,
  bool isStatusText = false,
}) {
  return SizedBox(
    height: 90,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        /// Same fixed icon area for all 3 items
        SizedBox(height: 54, width: 54, child: Center(child: imageArea)),

        const SizedBox(height: 5),

        /// Same fixed text area for all 3 items
        SizedBox(
          height: 29,
          width: double.infinity,
          child: Center(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: titleColor,
                fontSize: isStatusText ? 13 : 11,
                height: 1.08,
                fontWeight: isStatusText ? FontWeight.w900 : FontWeight.w800,
                letterSpacing: .2,
                fontFamily: "Iranyekanregular",
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

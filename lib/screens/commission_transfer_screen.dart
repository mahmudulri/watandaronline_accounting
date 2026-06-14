import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/widgets/default_button.dart';
import '../controllers/categories_list_controller.dart';
import '../controllers/only_service_controller.dart';
import '../controllers/selling_price_controller.dart';
import '../controllers/transferlist_controller.dart';
import '../global controller/languages_controller.dart';
import '../utils/colors.dart';
import '../widgets/custom_text.dart';
import 'create_transfer_screen.dart';

class CommissionTransferScreen extends StatefulWidget {
  CommissionTransferScreen({super.key});

  @override
  State<CommissionTransferScreen> createState() =>
      _CommissionTransferScreenState();
}

class _CommissionTransferScreenState extends State<CommissionTransferScreen> {
  LanguagesController languagesController = Get.put(LanguagesController());

  TransferlistController transferlistController = Get.put(
    TransferlistController(),
  );

  final SellingPriceController sellingPriceController = Get.put(
    SellingPriceController(),
  );

  final box = GetStorage();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    transferlistController.fetchdata();

    sellingPriceController.fetchpriceData();
    serviceController.fetchservices();
  }

  CategorisListController categorisListController = Get.put(
    CategorisListController(),
  );

  final OnlyServiceController serviceController = Get.put(
    OnlyServiceController(),
  );
  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xff02153A),
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: Icon(Icons.arrow_back, color: Colors.white),
        ),
        elevation: 0.0,
        scrolledUnderElevation: 0.0,
        backgroundColor: const Color(0xff02153A),
        centerTitle: true,
        title: Text(
          languagesController.tr("TRANSFER_COMISSION"),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      resizeToAvoidBottomInset: false,
      body: Container(
        height: screenHeight,
        width: screenWidth,
        decoration: BoxDecoration(),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                height: 50,
                width: screenWidth,
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            width: 1,
                            color: Colors.grey.shade400,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: TextField(
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: languagesController.tr("SEARCH"),
                              hintStyle: TextStyle(
                                color: Colors.grey,
                                fontSize: screenHeight * 0.020,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: DefaultButton(
                        buttonName: languagesController.tr("CREATE_NEW"),
                        onPressed: () {
                          Get.to(() => CreateTransferScreen());
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Obx(() {
                  final loading = transferlistController.isLoading.value;

                  if (loading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xffF4C542),
                      ),
                    );
                  }

                  final requests =
                      transferlistController
                          .alltransferlist
                          .value
                          .data
                          ?.requests ??
                      [];

                  if (requests.isEmpty) {
                    return Center(
                      child: Text(
                        languagesController.tr("NO_DATA_FOUND"),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final data = requests[index];

                      return Container(
                        width: screenWidth,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xff112B5A), Color(0xff071B3B)],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(.09),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.18),
                              blurRadius: 12,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: -22,
                              right: -22,
                              child: Container(
                                height: 90,
                                width: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(.035),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        height: 46,
                                        width: 46,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(
                                            0xffF4C542,
                                          ).withOpacity(.14),
                                          border: Border.all(
                                            color: const Color(
                                              0xffF4C542,
                                            ).withOpacity(.22),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.account_balance_wallet_rounded,
                                          color: Color(0xffF4C542),
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          languagesController.tr(
                                            "TRANSFER_REQUEST",
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      _statusChip(data.status.toString()),
                                    ],
                                  ),

                                  const SizedBox(height: 14),

                                  _infoRow(
                                    title: languagesController.tr("AMOUNT"),
                                    value: data.amount.toString(),
                                    isAmount: true,
                                  ),

                                  const SizedBox(height: 8),

                                  _infoRow(
                                    title: languagesController.tr("STATUS"),
                                    value: data.status.toString(),
                                  ),

                                  if (data.adminNotes.toString() != "null" &&
                                      data.adminNotes
                                          .toString()
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    _infoRow(
                                      title: languagesController.tr("NOTES"),
                                      value: data.adminNotes.toString(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _infoRow({
  required String title,
  required String value,
  bool isAmount = false,
}) {
  return Row(
    children: [
      Expanded(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withOpacity(.62),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: isAmount ? const Color(0xffF4C542) : Colors.white,
            fontSize: isAmount ? 15 : 13,
            fontWeight: isAmount ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

Widget _statusChip(String status) {
  final statusLower = status.toLowerCase();

  Color bgColor;
  Color textColor;

  if (statusLower == "approved" || statusLower == "success") {
    bgColor = Colors.green.withOpacity(.16);
    textColor = Colors.greenAccent;
  } else if (statusLower == "pending") {
    bgColor = const Color(0xffF4C542).withOpacity(.16);
    textColor = const Color(0xffF4C542);
  } else if (statusLower == "rejected" || statusLower == "failed") {
    bgColor = Colors.redAccent.withOpacity(.16);
    textColor = Colors.redAccent;
  } else {
    bgColor = const Color(0xff0A84FF).withOpacity(.16);
    textColor = const Color(0xff8BC7FF);
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(50),
      color: bgColor,
      border: Border.all(color: textColor.withOpacity(.25)),
    ),
    child: Text(
      status,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: textColor,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

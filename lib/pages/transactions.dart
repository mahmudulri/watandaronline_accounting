import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/controllers/language_controller.dart';
import 'package:watandaronline/utils/colors.dart';

import '../controllers/transaction_controller.dart';
import '../global controller/languages_controller.dart';

class TransactionsPage extends StatelessWidget {
  TransactionsPage({super.key});
  final transactionController = Get.find<TransactionController>();
  final languagesController = Get.find<LanguagesController>();

  final box = GetStorage();

  final TextEditingController dateController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // transactionController.fetchTransactionData();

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
          automaticallyImplyLeading: false,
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
            languagesController.tr("TRANSACTIONS"),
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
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
                              Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(
                                    0xffF0B953,
                                  ).withOpacity(.15),
                                  border: Border.all(
                                    color: const Color(
                                      0xffF0B953,
                                    ).withOpacity(.25),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                  color: Color(0xffF0B953),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: TextField(
                                  controller: dateController,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: "dd/mm/yyyy",
                                    hintStyle: TextStyle(
                                      color: Colors.white.withOpacity(.45),
                                      fontSize: 15,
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

                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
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
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: Color(0xff010E2A),
                              size: 20,
                            ),

                            const SizedBox(width: 8),

                            Text(
                              languagesController.tr("SEARCH"),
                              style: const TextStyle(
                                color: Color(0xff010E2A),
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      "${languagesController.tr("ALL") + " " + languagesController.tr("TRANSACTIONS")}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Expanded(
                  child: Obx(() {
                    if (transactionController.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    } else if (transactionController
                                .alltransactionlist
                                .value
                                .data ==
                            null ||
                        transactionController
                            .alltransactionlist
                            .value
                            .data!
                            .resellerBalanceTransactions
                            .isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset("assets/icons/empty.png", height: 80),
                            Text(
                              languagesController.tr("NO_DATA_FOUND"),
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return ListView.builder(
                        physics: BouncingScrollPhysics(),
                        itemCount: transactionController
                            .alltransactionlist
                            .value
                            .data!
                            .resellerBalanceTransactions
                            .length,
                        itemBuilder: (context, index) {
                          final data = transactionController
                              .alltransactionlist
                              .value
                              .data!
                              .resellerBalanceTransactions[index];
                          return Container(
                            width: screenWidth,
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xff0B2A66), Color(0xff04163E)],
                              ),
                              border: Border.all(
                                color: data.status.toString() == "debit"
                                    ? const Color(0xffFF5C5C).withOpacity(.30)
                                    : const Color(0xff39D98A).withOpacity(.30),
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
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    height: 48,
                                    width: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: data.status.toString() == "debit"
                                          ? const Color(
                                              0xffFF5C5C,
                                            ).withOpacity(.15)
                                          : const Color(
                                              0xff39D98A,
                                            ).withOpacity(.15),
                                      border: Border.all(
                                        color: data.status.toString() == "debit"
                                            ? const Color(
                                                0xffFF5C5C,
                                              ).withOpacity(.25)
                                            : const Color(
                                                0xff39D98A,
                                              ).withOpacity(.25),
                                      ),
                                    ),
                                    child: Icon(
                                      data.status.toString() == "debit"
                                          ? Icons.arrow_upward_rounded
                                          : Icons.arrow_downward_rounded,
                                      color: data.status.toString() == "debit"
                                          ? const Color(0xffFF5C5C)
                                          : const Color(0xff39D98A),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data.reseller!.contactName.toString(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          DateFormat("dd-MM-yyyy").format(
                                            DateTime.parse(
                                              data.createdAt.toString(),
                                            ),
                                          ),
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              .60,
                                            ),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          color:
                                              data.status.toString() == "debit"
                                              ? const Color(
                                                  0xffFF5C5C,
                                                ).withOpacity(.12)
                                              : const Color(
                                                  0xff39D98A,
                                                ).withOpacity(.12),
                                        ),
                                        child: Text(
                                          data.status.toString().toUpperCase(),
                                          style: TextStyle(
                                            color:
                                                data.status.toString() ==
                                                    "debit"
                                                ? const Color(0xffFF5C5C)
                                                : const Color(0xff39D98A),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        "${box.read("currency_code")} ${NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 2).format(double.parse(data.amount.toString()))}",
                                        style: TextStyle(
                                          color:
                                              data.status.toString() == "debit"
                                              ? const Color(0xffFF5C5C)
                                              : const Color(0xff39D98A),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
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
                    }
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

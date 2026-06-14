import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/hawala_currency_controller.dart';
import '../global controller/languages_controller.dart';

class HawalaCurrencyScreen extends StatefulWidget {
  const HawalaCurrencyScreen({super.key});

  @override
  State<HawalaCurrencyScreen> createState() => _HawalaCurrencyScreenState();
}

class _HawalaCurrencyScreenState extends State<HawalaCurrencyScreen> {
  final box = GetStorage();

  final HawalaCurrencyController hawalacurrencycontroller = Get.put(
    HawalaCurrencyController(),
  );

  final LanguagesController languagesController = Get.put(
    LanguagesController(),
  );

  static const Color bgColor = Color(0xff010E2A);
  static const Color tableBgOne = Color(0xff062A63);
  static const Color tableBgTwo = Color(0xff02153A);
  static const Color goldColor = Color(0xffF0B953);
  static const Color greenColor = Color(0xff36F2B2);
  static const Color blueTextColor = Color(0xff58A6FF);
  static const Color borderBlue = Color(0xff1476FF);

  @override
  void initState() {
    super.initState();
    hawalacurrencycontroller.fetchcurrency();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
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
            color: goldColor,
            size: 20,
          ),
        ),
        title: Text(
          languagesController.tr("HAWALA_RATES"),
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
        color: bgColor,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          child: Obx(() {
            if (hawalacurrencycontroller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: goldColor),
              );
            }

            final rates =
                hawalacurrencycontroller.allcurrencylist.value.data?.rates ??
                [];

            if (rates.isEmpty) {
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

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [tableBgOne, tableBgTwo],
                ),
                border: Border.all(color: borderBlue.withOpacity(.35)),
                boxShadow: [
                  BoxShadow(
                    color: borderBlue.withOpacity(.18),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  children: [
                    _tableHeader(),
                    Expanded(
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: rates.length,
                        itemBuilder: (context, index) {
                          final data = rates[index];

                          return _rateRow(
                            amount: data.amount.toString(),
                            from: data.fromCurrency?.name.toString() ?? "-",
                            fromSymbol:
                                data.fromCurrency?.symbol.toString() ?? "",
                            to: data.toCurrency?.name.toString() ?? "-",
                            toSymbol: data.toCurrency?.symbol.toString() ?? "",
                            buying: data.buyRate.toString(),
                            selling: data.sellRate.toString(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.06),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(.08)),
        ),
      ),
      child: Row(
        children: [
          _headerCell(languagesController.tr("AMOUNT"), flex: 2),
          _headerCell(languagesController.tr("FROM"), flex: 2),
          _headerCell(languagesController.tr("TO"), flex: 2),
          _headerCell(languagesController.tr("BUYING"), flex: 2),
          _headerCell(languagesController.tr("SELLING"), flex: 2),
        ],
      ),
    );
  }

  Widget _headerCell(String title, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: Colors.white.withOpacity(.08)),
          ),
        ),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _rateRow({
    required String amount,
    required String from,
    required String fromSymbol,
    required String to,
    required String toSymbol,
    required String buying,
    required String selling,
  }) {
    return Container(
      height: 74,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(.08)),
        ),
      ),
      child: Row(
        children: [
          _bodyCell(
            flex: 2,
            child: Text(
              amount,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: goldColor,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          _bodyCell(
            flex: 2,
            child: _currencyMiniInfo(name: from, symbol: fromSymbol),
          ),
          _bodyCell(
            flex: 2,
            child: _currencyMiniInfo(name: to, symbol: toSymbol),
          ),
          _bodyCell(
            flex: 2,
            child: Text(
              buying,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: greenColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _bodyCell(
            flex: 2,
            child: Text(
              selling,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: blueTextColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bodyCell({required Widget child, required int flex}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: Colors.white.withOpacity(.08)),
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _currencyMiniInfo({required String name, required String symbol}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          symbol.isEmpty ? name : symbol,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(.60),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/hawala_currency_controller.dart';
import '../global controller/languages_controller.dart';
import '../utils/colors.dart';

class HawalaCurrencyScreen extends StatefulWidget {
  const HawalaCurrencyScreen({super.key});

  @override
  State<HawalaCurrencyScreen> createState() => _HawalaCurrencyScreenState();
}

class _HawalaCurrencyScreenState extends State<HawalaCurrencyScreen> {
  final box = GetStorage();

  HawalaCurrencyController hawalacurrencycontroller = Get.put(
    HawalaCurrencyController(),
  );
  LanguagesController languagesController = Get.put(LanguagesController());

  @override
  void initState() {
    super.initState();
    hawalacurrencycontroller.fetchcurrency();
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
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
        decoration: BoxDecoration(),
        child: Padding(
          padding: EdgeInsets.all(12.0),
          child: Column(
            children: [
              Expanded(
                child: Obx(
                  () => hawalacurrencycontroller.isLoading.value == false
                      ? ListView.builder(
                          itemCount: hawalacurrencycontroller
                              .allcurrencylist
                              .value
                              .data!
                              .rates!
                              .length,
                          itemBuilder: (context, index) {
                            final data = hawalacurrencycontroller
                                .allcurrencylist
                                .value
                                .data!
                                .rates![index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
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
                                  color: Colors.white.withOpacity(.08),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(.15),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          height: 42,
                                          width: 42,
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
                                            Icons.currency_exchange_rounded,
                                            color: Color(0xffF0B953),
                                            size: 22,
                                          ),
                                        ),

                                        const SizedBox(width: 12),

                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "${data.fromCurrency!.name} → ${data.toCurrency!.name}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),

                                              const SizedBox(height: 4),

                                              Text(
                                                "${languagesController.tr("AMOUNT")} : ${data.amount}",
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withOpacity(.60),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              .05,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(
                                                .08,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            data.toCurrency!.symbol.toString(),
                                            style: const TextStyle(
                                              color: Color(0xffF0B953),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 14),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: _hawalaRateBox(
                                            title: languagesController.tr(
                                              "BUYING",
                                            ),
                                            value: data.buyRate.toString(),
                                            symbol: data.toCurrency!.symbol
                                                .toString(),
                                            icon: Icons.trending_down_rounded,
                                            color: const Color(0xffF0B953),
                                          ),
                                        ),

                                        const SizedBox(width: 10),

                                        Expanded(
                                          child: _hawalaRateBox(
                                            title: languagesController.tr(
                                              "SELLING",
                                            ),
                                            value: data.sellRate.toString(),
                                            symbol: data.toCurrency!.symbol
                                                .toString(),
                                            icon: Icons.trending_up_rounded,
                                            color: const Color(0xff39D98A),
                                          ),
                                        ),
                                      ],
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
    );
  }
}

Widget _hawalaRateBox({
  required String title,
  required String value,
  required String symbol,
  required IconData icon,
  required Color color,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.04),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withOpacity(.08)),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 5),
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(.65),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Text(
          "$value $symbol",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

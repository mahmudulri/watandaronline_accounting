import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/add_selling_price_controller.dart';
import '../controllers/only_cat_controller.dart';
import '../controllers/only_service_controller.dart';
import '../global controller/languages_controller.dart';
import '../models/categories_service_model.dart';

class CreateSellingPriceScreen extends StatefulWidget {
  const CreateSellingPriceScreen({super.key});

  @override
  State<CreateSellingPriceScreen> createState() =>
      _CreateSellingPriceScreenState();
}

class _CreateSellingPriceScreenState extends State<CreateSellingPriceScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final OnlyCatController onlycatController = Get.find<OnlyCatController>();
  final OnlyServiceController serviceController =
      Get.find<OnlyServiceController>();
  final AddSellingPriceController addSellingPriceController =
      Get.find<AddSellingPriceController>();

  final box = GetStorage();

  List<Map<String, String>> commissionTypeList = [];

  static const Color bgColor = Color(0xff071B3B);
  static const Color cardColor = Color(0xff112B5A);
  static const Color primaryBlue = Color(0xff0A84FF);
  static const Color goldColor = Color(0xffF4C542);
  static const Color darkGold = Color(0xffD4A017);

  @override
  void initState() {
    super.initState();

    commissionTypeList = [
      {"name": languagesController.tr("PERCENTAGE"), "value": "percentage"},
      {"name": languagesController.tr("FIXED"), "value": "fixed"},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        backgroundColor: const Color(0xff02153A),
        elevation: 0.0,
        centerTitle: true,
        title: Text(
          languagesController.tr("CREATE_SELLING_PRICE"),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        color: bgColor,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
          children: [
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldTitle(languagesController.tr("AMOUNT")),
                  const SizedBox(height: 8),
                  _premiumTextField(
                    hintText: "Enter amount",
                    controller: addSellingPriceController.amountController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 18),
                  _fieldTitle(languagesController.tr("COMMISSION_TYPE")),
                  const SizedBox(height: 8),
                  _commissionTypeBox(context),
                  const SizedBox(height: 18),
                  _fieldTitle(languagesController.tr("SERVICE")),
                  const SizedBox(height: 8),
                  _serviceSelectBox(context),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Obx(
              () => _createButton(
                title: addSellingPriceController.isLoading.value == false
                    ? languagesController.tr("CREATE_NOW")
                    : languagesController.tr("PLEASE_WAIT"),
                onTap: () {
                  if (addSellingPriceController
                          .amountController
                          .text
                          .isNotEmpty &&
                      addSellingPriceController.commissiontype.value != "" &&
                      addSellingPriceController
                          .serviceidcontroller
                          .text
                          .isNotEmpty) {
                    addSellingPriceController.createnow();
                  } else {
                    Fluttertoast.showToast(
                      msg: "Fill data",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.CENTER,
                      timeInSecForIosWeb: 1,
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cardColor, bgColor],
        ),
        border: Border.all(color: Colors.white.withOpacity(.09)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.18),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _fieldTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white.withOpacity(.72),
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _premiumTextField({
    required String hintText,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(.07),
        border: Border.all(color: Colors.white.withOpacity(.10)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        cursorColor: goldColor,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(.42),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _commissionTypeBox(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _showCommissionTypeDialog(context);
      },
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withOpacity(.07),
          border: Border.all(color: Colors.white.withOpacity(.10)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Obx(
                () => Text(
                  addSellingPriceController.commitype.value.toString().isEmpty
                      ? languagesController.tr("COMMISSION_TYPE")
                      : addSellingPriceController.commitype.value.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                        addSellingPriceController.commitype.value
                            .toString()
                            .isEmpty
                        ? Colors.white.withOpacity(.42)
                        : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white.withOpacity(.65),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  void _showCommissionTypeDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(.65),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cardColor, bgColor],
              ),
              border: Border.all(color: Colors.white.withOpacity(.10)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: goldColor.withOpacity(.14),
                      ),
                      child: const Icon(
                        Icons.percent_rounded,
                        color: goldColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        languagesController.tr("COMMISSION_TYPE"),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white.withOpacity(.70),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: commissionTypeList.length,
                  itemBuilder: (context, index) {
                    final item = commissionTypeList[index];

                    return GestureDetector(
                      onTap: () {
                        addSellingPriceController.commitype.value = item["name"]
                            .toString();
                        addSellingPriceController.commissiontype.value =
                            item["value"].toString();
                        Navigator.pop(context);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withOpacity(.07),
                          border: Border.all(
                            color: Colors.white.withOpacity(.10),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item["name"].toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white54,
                              size: 15,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _serviceSelectBox(BuildContext context) {
    return Obx(() {
      final hasService = addSellingPriceController.serviceName.value
          .toString()
          .isNotEmpty;

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withOpacity(.07),
          border: Border.all(color: Colors.white.withOpacity(.10)),
        ),
        child: Row(
          children: [
            Container(
              height: 66,
              width: 66,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withOpacity(.08),
                border: Border.all(color: Colors.white.withOpacity(.10)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: hasService
                    ? Image.network(
                        addSellingPriceController.logolink.value.toString(),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.business_rounded,
                            color: goldColor,
                            size: 30,
                          );
                        },
                      )
                    : const Icon(
                        Icons.business_rounded,
                        color: goldColor,
                        size: 30,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: hasService
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          addSellingPriceController.serviceName.value
                              .toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: primaryBlue.withOpacity(.16),
                            border: Border.all(
                              color: primaryBlue.withOpacity(.25),
                            ),
                          ),
                          child: Text(
                            addSellingPriceController.catName.value.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xff8BC7FF),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Text(
                      languagesController.tr("SERVICE"),
                      style: TextStyle(
                        color: Colors.white.withOpacity(.42),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  barrierColor: Colors.black.withOpacity(.65),
                  builder: (context) {
                    return Dialog(
                      insetPadding: EdgeInsets.zero,
                      backgroundColor: Colors.transparent,
                      child: ServiceBox(),
                    );
                  },
                );
              },
              child: Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [goldColor, darkGold],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: goldColor.withOpacity(.22),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xff071B3B),
                  size: 26,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _createButton({required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: addSellingPriceController.isLoading.value ? null : onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [goldColor, darkGold],
          ),
          boxShadow: [
            BoxShadow(
              color: goldColor.withOpacity(.28),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xff071B3B),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class ServiceBox extends StatelessWidget {
  ServiceBox({super.key});

  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final OnlyCatController onlycatController = Get.find<OnlyCatController>();
  final OnlyServiceController serviceController =
      Get.find<OnlyServiceController>();
  final AddSellingPriceController addSellingPriceController =
      Get.find<AddSellingPriceController>();

  final box = GetStorage();

  static const Color bgColor = Color(0xff071B3B);
  static const Color cardColor = Color(0xff112B5A);
  static const Color primaryBlue = Color(0xff0A84FF);
  static const Color goldColor = Color(0xffF4C542);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Container(
        height: screenHeight * .72,
        width: screenWidth,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cardColor, bgColor],
          ),
          border: Border.all(color: Colors.white.withOpacity(.10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.30),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: goldColor.withOpacity(.14),
                  ),
                  child: const Icon(
                    Icons.business_rounded,
                    color: goldColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    languagesController.tr("SERVICE"),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(.08),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white.withOpacity(.70),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Obx(() {
                final loading =
                    serviceController.isLoading.value ||
                    onlycatController.isLoading.value;

                if (loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: goldColor),
                  );
                }

                final services =
                    serviceController.allservices.value.data?.services ?? [];

                if (services.isEmpty) {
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

                return GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: services.length,
                  itemBuilder: (context, index) {
                    final data = services[index];

                    final categoryName = onlycatController
                        .onlycategorieslist
                        .value
                        .data
                        ?.servicecategories
                        ?.firstWhere(
                          (cat) =>
                              cat.id.toString() ==
                              data.serviceCategoryId.toString(),
                          orElse: () => Servicecategory(categoryName: ''),
                        )
                        .categoryName
                        .toString();

                    return GestureDetector(
                      onTap: () {
                        addSellingPriceController.serviceidcontroller.text =
                            data.id.toString();

                        addSellingPriceController.catName.value =
                            categoryName ?? "";

                        addSellingPriceController.logolink.value = data
                            .company!
                            .companyLogo
                            .toString();

                        addSellingPriceController.serviceName.value = data
                            .company!
                            .companyName
                            .toString();

                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withOpacity(.07),
                          border: Border.all(
                            color: Colors.white.withOpacity(.10),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: Colors.white.withOpacity(.08),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child:
                                    data.company?.companyLogo == null ||
                                        data.company!.companyLogo
                                            .toString()
                                            .isEmpty
                                    ? const Icon(
                                        Icons.business_rounded,
                                        color: goldColor,
                                        size: 25,
                                      )
                                    : Image.network(
                                        data.company!.companyLogo.toString(),
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.business_rounded,
                                                color: goldColor,
                                                size: 25,
                                              );
                                            },
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data.company?.companyName.toString() ?? "",
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              categoryName ?? "",
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xff8BC7FF),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

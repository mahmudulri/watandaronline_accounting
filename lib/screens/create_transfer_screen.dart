import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/widgets/default_button.dart';

import '../controllers/add_selling_price_controller.dart';

import '../controllers/categories_list_controller.dart';
import '../controllers/create_transfer_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/only_service_controller.dart';
import '../global controller/languages_controller.dart';

import '../utils/colors.dart';

import '../widgets/custom_text.dart';
import 'commission_transfer_screen.dart';
import 'selling_price_screen.dart';

class CreateTransferScreen extends StatefulWidget {
  const CreateTransferScreen({super.key});

  @override
  State<CreateTransferScreen> createState() => _CreateTransferScreenState();
}

class _CreateTransferScreenState extends State<CreateTransferScreen> {
  LanguagesController languagesController = Get.put(LanguagesController());

  final dashboardController = Get.find<DashboardController>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller.amountController.clear();
  }

  CreateTransferController controller = Get.put(CreateTransferController());
  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;

    LanguagesController languagesController = Get.put(LanguagesController());

    final box = GetStorage();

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
          languagesController.tr("CREATE_TRANSFER_REQUEST"),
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
        color: const Color(0xff071B3B),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xff112B5A), Color(0xff071B3B)],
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldTitle(languagesController.tr("AMOUNT")),
                  const SizedBox(height: 8),

                  Container(
                    height: 58,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.white.withOpacity(.07),
                      border: Border.all(color: Colors.white.withOpacity(.10)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            keyboardType: TextInputType.phone,
                            controller: controller.amountController,
                            cursorColor: const Color(0xffF4C542),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: languagesController.tr("AMOUNT"),
                              hintStyle: TextStyle(
                                color: Colors.white.withOpacity(.42),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Container(
                          height: 34,
                          width: 1,
                          color: Colors.white.withOpacity(.14),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          flex: 2,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: KText(
                                  text: dashboardController
                                      .alldashboardData
                                      .value
                                      .data!
                                      .userInfo!
                                      .totalearning
                                      .toString(),
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                " / ",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.55),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  controller.amountController.text =
                                      dashboardController
                                          .alldashboardData
                                          .value
                                          .data!
                                          .userInfo!
                                          .totalearning
                                          .toString();
                                },
                                child: const KText(
                                  text: "All",
                                  color: Color(0xffF4C542),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Obx(
              () => GestureDetector(
                onTap: controller.isLoading.value
                    ? null
                    : () {
                        if (controller.amountController.text.isNotEmpty) {
                          controller.createnow();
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
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xffF4C542), Color(0xffD4A017)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xffF4C542).withOpacity(.28),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      controller.isLoading.value == false
                          ? languagesController.tr("CREATE_NOW")
                          : languagesController.tr("PLEASE_WAIT"),
                      style: const TextStyle(
                        color: Color(0xff071B3B),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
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

class ServiceBox extends StatelessWidget {
  ServiceBox({super.key});

  final OnlyServiceController serviceController = Get.put(
    OnlyServiceController(),
  );

  final categorisListController = Get.find<CategorisListController>();
  AddSellingPriceController addSellingPriceController = Get.put(
    AddSellingPriceController(),
  );
  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.all(20.0),
      child: Container(
        height: 500,
        width: screenWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Obx(
            () => serviceController.isLoading.value == false
                ? GridView.builder(
                    physics: BouncingScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 2.0,
                      mainAxisSpacing: 4.0,
                      childAspectRatio: 0.7,
                    ),
                    itemCount: serviceController
                        .allservices
                        .value
                        .data!
                        .services
                        .length,
                    itemBuilder: (context, index) {
                      final data = serviceController
                          .allservices
                          .value
                          .data!
                          .services[index];
                      return Padding(
                        padding: EdgeInsets.all(3.0),
                        child: GestureDetector(
                          onTap: () {
                            // addSellingPriceController.serviceidcontroller.text =
                            //     data.id.toString();

                            // addSellingPriceController.catName.value =
                            //     categorisListController.allcategorieslist.value
                            //         .data!.servicecategories!
                            //         .firstWhere(
                            //           (cat) =>
                            //               cat.id.toString() ==
                            //               data.serviceCategoryId.toString(),
                            //           orElse: () =>
                            //               Servicecategory(categoryName: ''),
                            //         )
                            //         .categoryName
                            //         .toString();

                            // addSellingPriceController.logolink.value =
                            //     data.company!.companyLogo.toString();

                            // addSellingPriceController.serviceName.value =
                            //     data.company!.companyName.toString();

                            // Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  spreadRadius: 2,
                                  blurRadius: 2,
                                  offset: Offset(0, 0),
                                ),
                              ],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: NetworkImage(
                                          data.company!.companyLogo.toString(),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Column(
                                    children: [
                                      Text(
                                        textAlign: TextAlign.center,
                                        data.company!.companyName.toString(),
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      // Text(data.serviceCategoryId.toString()),
                                      // Text(
                                      //   categorisListController
                                      //       .allcategorieslist
                                      //       .value
                                      //       .data!
                                      //       .servicecategories!
                                      //       .firstWhere(
                                      //         (cat) =>
                                      //             cat.id.toString() ==
                                      //             data.serviceCategoryId
                                      //                 .toString(),
                                      //         orElse: () => Servicecategory(
                                      //             categoryName: ''),
                                      //       )
                                      //       .categoryName
                                      //       .toString(),
                                      //   style: TextStyle(
                                      //     fontFamily:
                                      //         box.read("language").toString() ==
                                      //                 "Fa"
                                      //             ? Get.find<FontController>()
                                      //                 .currentFont
                                      //             : null,
                                      //   ),
                                      // ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }
}

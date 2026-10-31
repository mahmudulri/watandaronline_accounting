import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/controllers/bundles_controller.dart';
import 'package:watandaronline/controllers/categories_list_controller.dart';
import 'package:watandaronline/controllers/country_list_controller.dart';
import 'package:watandaronline/controllers/service_controller.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/screens/recharge_screen.dart';
import 'package:watandaronline/screens/social_recharge.dart';
import 'package:watandaronline/utils/colors.dart';

import '../controllers/language_controller.dart';
import '../global controller/languages_controller.dart';
import 'social_recharge_screen.dart';

class NewServiceScreen extends StatefulWidget {
  NewServiceScreen({super.key});

  @override
  State<NewServiceScreen> createState() => _NewServiceScreenState();
}

class _NewServiceScreenState extends State<NewServiceScreen> {
  final languagesController = Get.find<LanguagesController>();

  final categorisListController = Get.find<CategorisListController>();

  final box = GetStorage();

  // final countryListController = Get.find<CountryListController>();

  final bundleController = Get.find<BundleController>();

  final serviceController = Get.find<ServiceController>();

  final List<String> imageList = [
    "assets/icons/social-media1.png",
    "assets/icons/intcall.png",
    "assets/icons/social-media3.png",
    "assets/icons/social-media4.png",
    "assets/icons/social-media5.png",
    "assets/icons/social-media6.png",
    "assets/icons/social-media7.png",
  ];

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: const Color(0xff02153A),
        appBar: AppBar(
          scrolledUnderElevation: 0.0,
          leading: GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back, color: Colors.white),
          ),
          backgroundColor: const Color(0xff02153A),
          elevation: 0.0,
          centerTitle: true,
          title: Text(
            languagesController.tr("SERVICES"),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        body: Container(
          color: const Color(0xff02153A),
          height: screenHeight,
          width: screenWidth,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Obx(
              () => categorisListController.isLoading.value == false
                  ? GridView.builder(
                      shrinkWrap: true,

                      physics: const BouncingScrollPhysics(),

                      padding: const EdgeInsets.symmetric(horizontal: 12),

                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,

                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,

                            childAspectRatio: .70,
                          ),

                      itemCount:
                          categorisListController.finalArrayCatList.length,

                      itemBuilder: (context, index) {
                        final data =
                            categorisListController.finalArrayCatList[index];

                        return GestureDetector(
                          onTap: () {
                            serviceController.reserveDigit.clear();

                            bundleController.finalList.clear();

                            box.write("maxlength", data["phoneNumberLength"]);

                            box.write("validity_type", "");

                            box.write("company_id", "");

                            box.write("search_tag", "");

                            box.write("country_id", data["countryId"]);

                            box.write(
                              "service_category_id",
                              data["categoryId"],
                            );

                            box.write("catName", data["categoryName"]);

                            bundleController.initialpage = 1;

                            if (data["type"] == "social") {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SocialRechargeScreen(),
                                ),
                              );
                            } else {
                              box.write("catName", data["categoryName"]);

                              Get.toNamed(rechargescreen);
                            }
                          },

                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),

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
                                  width: 1,
                                ),

                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(.20),

                                    blurRadius: 12,
                                    spreadRadius: 1,

                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),

                              child: Stack(
                                children: [
                                  /// GLOW EFFECT
                                  Positioned(
                                    top: -20,
                                    right: -20,

                                    child: Container(
                                      height: 80,
                                      width: 80,

                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,

                                        color: Colors.white.withOpacity(.04),
                                      ),
                                    ),
                                  ),

                                  Padding(
                                    padding: const EdgeInsets.all(10),

                                    child: Column(
                                      children: [
                                        /// TOP IMAGE
                                        Expanded(
                                          flex: 5,

                                          child: Center(
                                            child: Container(
                                              height: 65,
                                              width: 65,

                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(22),

                                                gradient: LinearGradient(
                                                  colors: [
                                                    Colors.white.withOpacity(
                                                      .08,
                                                    ),

                                                    Colors.white.withOpacity(
                                                      .03,
                                                    ),
                                                  ],
                                                ),

                                                border: Border.all(
                                                  color: Colors.white
                                                      .withOpacity(.08),
                                                ),
                                              ),

                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  6,
                                                ),

                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(18),

                                                  child:
                                                      data["type"] ==
                                                          "nonsocial"
                                                      ? Image.network(
                                                          data["countryImage"],

                                                          fit: BoxFit.cover,
                                                        )
                                                      : Image.asset(
                                                          imageList[index],

                                                          fit: BoxFit.contain,
                                                        ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        /// TITLE
                                        Expanded(
                                          flex: 3,

                                          child: Center(
                                            child: Text(
                                              data["categoryName"],

                                              textAlign: TextAlign.center,

                                              maxLines: 2,

                                              overflow: TextOverflow.ellipsis,

                                              style: const TextStyle(
                                                color: Colors.white,

                                                fontSize: 12,

                                                fontWeight: FontWeight.w600,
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
                        );
                      },
                    )
                  : Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      ),
    );
  }
}

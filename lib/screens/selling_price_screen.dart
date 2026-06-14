import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/delete_selling_price_controller.dart';
import '../controllers/only_cat_controller.dart';
import '../controllers/only_service_controller.dart';
import '../controllers/selling_price_controller.dart';
import '../global controller/languages_controller.dart';
import '../routes/routes.dart';

class SellingPriceScreen extends StatefulWidget {
  const SellingPriceScreen({super.key});

  @override
  State<SellingPriceScreen> createState() => _SellingPriceScreenState();
}

class _SellingPriceScreenState extends State<SellingPriceScreen> {
  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final SellingPriceController sellingPriceController =
      Get.find<SellingPriceController>();
  final OnlyCatController onlycatController = Get.find<OnlyCatController>();
  final OnlyServiceController serviceController =
      Get.find<OnlyServiceController>();

  final box = GetStorage();

  final TextEditingController searchController = TextEditingController();
  String searchText = "";

  static const Color bgColor = Color(0xff071B3B);
  static const Color cardColor = Color(0xff112B5A);
  static const Color primaryBlue = Color(0xff0A84FF);
  static const Color goldColor = Color(0xffF4C542);
  static const Color darkGold = Color(0xffD4A017);

  @override
  void initState() {
    super.initState();
    onlycatController.fetchcategories();
    sellingPriceController.fetchpriceData();
    serviceController.fetchservices();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  dynamic _findService(dynamic data) {
    try {
      return serviceController.allservices.value.data!.services.firstWhere(
        (srvs) => srvs.id.toString() == data.serviceId.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  dynamic _findCategory(dynamic data) {
    try {
      return onlycatController.onlycategorieslist.value.data!.servicecategories
          .firstWhere(
            (cat) =>
                cat.id.toString() == data.service!.serviceCategoryId.toString(),
          );
    } catch (_) {
      return null;
    }
  }

  String _companyName(dynamic data) {
    final service = _findService(data);
    return service?.company?.companyName?.toString() ?? "-";
  }

  String _companyLogo(dynamic data) {
    final service = _findService(data);
    return service?.company?.companyLogo?.toString() ?? "";
  }

  String _categoryName(dynamic data) {
    final category = _findCategory(data);
    return category?.categoryName?.toString() ?? "-";
  }

  String _commissionType(dynamic data) {
    return data.commissionType.toString() == "percentage"
        ? languagesController.tr("PERCENTAGE")
        : languagesController.tr("FIXED");
  }

  List<dynamic> _filteredPricings() {
    final pricings =
        sellingPriceController.allpricelist.value.data?.pricings ?? [];

    if (searchText.trim().isEmpty) {
      return pricings;
    }

    final query = searchText.toLowerCase().trim();

    return pricings.where((item) {
      final company = _companyName(item).toLowerCase();
      final category = _categoryName(item).toLowerCase();
      final amount = item.amount.toString().toLowerCase();
      final commission = _commissionType(item).toLowerCase();

      return company.contains(query) ||
          category.contains(query) ||
          amount.contains(query) ||
          commission.contains(query);
    }).toList();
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
          languagesController.tr("SELLING_PRICE_2"),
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
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Column(
                  children: [
                    _topActionBar(),
                    const SizedBox(height: 14),
                    Expanded(
                      child: Obx(() {
                        final loading =
                            sellingPriceController.isLoading.value ||
                            serviceController.isLoading.value ||
                            onlycatController.isLoading.value;

                        if (loading) {
                          return const Center(
                            child: CircularProgressIndicator(color: goldColor),
                          );
                        }

                        final list = _filteredPricings();

                        if (list.isEmpty) {
                          return _emptyView();
                        }

                        return RefreshIndicator(
                          color: primaryBlue,
                          backgroundColor: Colors.white,
                          onRefresh: () async {
                            onlycatController.fetchcategories();
                            sellingPriceController.fetchpriceData();
                            serviceController.fetchservices();
                          },
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            itemCount: list.length,
                            itemBuilder: (context, index) {
                              final data = list[index];
                              return _priceCard(data);
                            },
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _premiumAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff071B3B), Color(0xff0A84FF)],
        ),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(.20),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _circleButton(
            icon: Icons.arrow_back_rounded,
            onTap: () {
              Get.back();
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                serviceController.fetchservices();
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    languagesController.tr("SELLING_PRICE_2"),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    languagesController.tr("SET_SALE_PRICE"),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(.72),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _circleButton(
            icon: Icons.refresh_rounded,
            onTap: () {
              onlycatController.fetchcategories();
              sellingPriceController.fetchpriceData();
              serviceController.fetchservices();
            },
          ),
        ],
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(.10),
          border: Border.all(color: Colors.white.withOpacity(.12)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _topActionBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withOpacity(.07),
              border: Border.all(color: Colors.white.withOpacity(.10)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                Icon(
                  Icons.search_rounded,
                  color: Colors.white.withOpacity(.62),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                    cursorColor: goldColor,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: languagesController.tr("SEARCH"),
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(.45),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                if (searchText.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      searchController.clear();
                      setState(() {
                        searchText = "";
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white.withOpacity(.65),
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {
            Get.toNamed(createsellingpricescreen);
          },
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
            child: Row(
              children: [
                const Icon(
                  Icons.add_rounded,
                  color: Color(0xff071B3B),
                  size: 22,
                ),
                const SizedBox(width: 4),
                Text(
                  languagesController.tr("CREATE_NEW"),
                  style: const TextStyle(
                    color: Color(0xff071B3B),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _priceCard(dynamic data) {
    final logo = _companyLogo(data);
    final company = _companyName(data);
    final category = _categoryName(data);
    final commission = _commissionType(data);
    final amount = data.amount.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _companyLogoBox(logo),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              company,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _categoryChip(category),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        title: languagesController.tr("COMMISSION_TYPE"),
                        value: commission,
                      ),
                      const SizedBox(height: 8),
                      _infoRow(
                        title: languagesController.tr("AMOUNT"),
                        value: amount,
                        isAmount: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _deleteButton(data.id.toString()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _companyLogoBox(String logo) {
    return Container(
      height: 64,
      width: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(.08),
        border: Border.all(color: Colors.white.withOpacity(.10)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: logo.isEmpty || logo == "null"
            ? const Icon(Icons.business_rounded, color: goldColor, size: 30)
            : Image.network(
                logo,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.business_rounded,
                    color: goldColor,
                    size: 30,
                  );
                },
              ),
      ),
    );
  }

  Widget _categoryChip(String text) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 105),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: primaryBlue.withOpacity(.16),
        border: Border.all(color: primaryBlue.withOpacity(.25)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xff8BC7FF),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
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
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isAmount ? goldColor : Colors.white,
            fontSize: isAmount ? 15 : 13,
            fontWeight: isAmount ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _deleteButton(String priceID) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          barrierColor: Colors.black.withOpacity(.65),
          builder: (context) {
            return DeleteDialog(priceID: priceID);
          },
        );
      },
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.redAccent.withOpacity(.13),
          border: Border.all(color: Colors.redAccent.withOpacity(.20)),
        ),
        child: const Icon(
          Icons.delete_rounded,
          color: Colors.redAccent,
          size: 21,
        ),
      ),
    );
  }

  Widget _emptyView() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: Colors.white.withOpacity(.06),
          border: Border.all(color: Colors.white.withOpacity(.10)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 68,
              width: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: goldColor.withOpacity(.14),
              ),
              child: const Icon(Icons.sell_rounded, color: goldColor, size: 34),
            ),
            const SizedBox(height: 14),
            Text(
              languagesController.tr("NO_DATA_FOUND"),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteDialog extends StatelessWidget {
  DeleteDialog({super.key, this.priceID});

  final String? priceID;

  final LanguagesController languagesController =
      Get.find<LanguagesController>();
  final DeleteSellingPriceController controller =
      Get.find<DeleteSellingPriceController>();

  static const Color bgColor = Color(0xff071B3B);
  static const Color cardColor = Color(0xff112B5A);
  static const Color goldColor = Color(0xffF4C542);
  static const Color darkGold = Color(0xffD4A017);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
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
        child: Stack(
          children: [
            Positioned(
              top: -35,
              right: -35,
              child: Container(
                height: 115,
                width: 115,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(.04),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.redAccent.withOpacity(.13),
                    border: Border.all(
                      color: Colors.redAccent.withOpacity(.22),
                    ),
                  ),
                  child: const Icon(
                    Icons.delete_forever_rounded,
                    color: Colors.redAccent,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  languagesController.tr("DO_YOU_WANT_TO_DELETE"),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),

                const SizedBox(height: 24),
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
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.white.withOpacity(.08),
                            border: Border.all(
                              color: Colors.white.withOpacity(.10),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              languagesController.tr("NO"),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          controller.deleteprice(priceID.toString());
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [goldColor, darkGold],
                            ),
                          ),
                          child: Center(
                            child: Obx(
                              () => Text(
                                controller.isLoading.value == false
                                    ? languagesController.tr("YES")
                                    : languagesController.tr("PLEASE_WAIT"),
                                style: const TextStyle(
                                  color: Color(0xff071B3B),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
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
          ],
        ),
      ),
    );
  }
}

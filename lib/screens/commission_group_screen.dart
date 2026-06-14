import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/widgets/auth_textfield.dart';

import '../controllers/add_commsion_group_controller.dart';
import '../controllers/commission_group_controller.dart';
import '../global controller/languages_controller.dart';

import '../utils/colors.dart';

class CommissionGroupScreen extends StatefulWidget {
  CommissionGroupScreen({super.key});

  @override
  State<CommissionGroupScreen> createState() => _CommissionGroupScreenState();
}

class _CommissionGroupScreenState extends State<CommissionGroupScreen> {
  final box = GetStorage();

  final languagesController = Get.find<LanguagesController>();

  final commissionlistController = Get.find<CommissionGroupController>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    commissionlistController.fetchGrouplist();
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xff02153A),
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
          languagesController.tr("COMMISSION_GROUP"),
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
        child: Padding(
          padding: EdgeInsets.all(12.0),
          child: Column(
            children: [
              Container(
                height: 52,
                width: screenWidth,
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withOpacity(.07),
                          border: Border.all(
                            color: Colors.white.withOpacity(.10),
                          ),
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
                                cursorColor: const Color(0xffF4C542),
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
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierColor: Colors.black.withOpacity(.65),
                            builder: (context) {
                              return Dialog(
                                backgroundColor: Colors.transparent,
                                insetPadding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(30),
                                  child: CreateGroupBox(),
                                ),
                              );
                            },
                          );
                        },
                        child: Container(
                          height: 52,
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_rounded,
                                color: Color(0xff071B3B),
                                size: 21,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  languagesController.tr("CREATE_NEW"),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xff071B3B),
                                  ),
                                ),
                              ),
                            ],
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
                  () => commissionlistController.isLoading.value == false
                      ? ListView.separated(
                          physics: BouncingScrollPhysics(),
                          separatorBuilder: (context, index) {
                            return SizedBox(height: 5);
                          },
                          itemCount: commissionlistController
                              .allgrouplist
                              .value
                              .data!
                              .groups!
                              .length,
                          itemBuilder: (context, index) {
                            final data = commissionlistController
                                .allgrouplist
                                .value
                                .data!
                                .groups![index];
                            return Container(
                              width: screenWidth,
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xff112B5A),
                                    Color(0xff071B3B),
                                  ],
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
                                        _infoRow(
                                          title: languagesController.tr(
                                            "GROUP_NAME",
                                          ),
                                          value: data.groupName.toString(),
                                        ),
                                        const SizedBox(height: 8),
                                        _infoRow(
                                          title: languagesController.tr(
                                            "AMOUNT",
                                          ),
                                          value: data.amount.toString(),
                                          isAmount: true,
                                        ),
                                        const SizedBox(height: 8),
                                        _infoRow(
                                          title: languagesController.tr(
                                            "COMMISSION_TYPE",
                                          ),
                                          value:
                                              data.commissionType.toString() ==
                                                  "percentage"
                                              ? languagesController.tr(
                                                  "PERCENTAGE",
                                                )
                                              : languagesController.tr("FIXED"),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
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
          color: isAmount ? const Color(0xffF4C542) : Colors.white,
          fontSize: isAmount ? 15 : 13,
          fontWeight: isAmount ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    ],
  );
}

class CreateGroupBox extends StatefulWidget {
  const CreateGroupBox({super.key});

  @override
  State<CreateGroupBox> createState() => _CreateGroupBoxState();
}

class _CreateGroupBoxState extends State<CreateGroupBox> {
  final box = GetStorage();

  final AddCommsionGroupController addCommsionGroupController =
      Get.find<AddCommsionGroupController>();

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  List<Map<String, String>> commissionTypeList = [];

  static const Color bgColor = Color(0xff071B3B);
  static const Color cardColor = Color(0xff112B5A);
  static const Color goldColor = Color(0xffF4C542);
  static const Color darkGold = Color(0xffD4A017);

  @override
  void initState() {
    super.initState();

    commissionTypeList = [
      {"name": languagesController.tr("PERCENTAGE"), "value": "percentage"},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: screenWidth,
      padding: const EdgeInsets.all(18),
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
            top: -38,
            right: -38,
            child: Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(.04),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogHeader(context),
              const SizedBox(height: 20),

              _fieldTitle(languagesController.tr("GROUP_NAME")),
              const SizedBox(height: 8),
              _premiumTextField(
                hintText: languagesController.tr("ENTER_GROUP_NAME"),
                controller: addCommsionGroupController.nameController,
              ),

              const SizedBox(height: 16),

              _fieldTitle(languagesController.tr("COMMISSION_TYPE")),
              const SizedBox(height: 8),
              _commissionTypeBox(context),

              const SizedBox(height: 16),

              _fieldTitle(languagesController.tr("AMOUNT")),
              const SizedBox(height: 8),
              _premiumTextField(
                hintText: languagesController.tr("ENTER_AMOUNT_OR_VALUE"),
                controller: addCommsionGroupController.amountController,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(flex: 2, child: _cancelButton(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Obx(
                      () => _createButton(
                        title:
                            addCommsionGroupController.isLoading.value == false
                            ? languagesController.tr("CREATE_NOW")
                            : languagesController.tr("PLEASE_WAIT"),
                        onTap: addCommsionGroupController.isLoading.value
                            ? null
                            : () {
                                if (addCommsionGroupController
                                        .nameController
                                        .text
                                        .isNotEmpty &&
                                    addCommsionGroupController
                                        .amountController
                                        .text
                                        .isNotEmpty &&
                                    addCommsionGroupController
                                            .commissiontype
                                            .value !=
                                        "") {
                                  addCommsionGroupController.createnow();
                                } else {
                                  Fluttertoast.showToast(
                                    msg: languagesController.tr(
                                      "FILL_DATA_CORRECTLY",
                                    ),
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.BOTTOM,
                                    timeInSecForIosWeb: 1,
                                    backgroundColor: Colors.red,
                                    textColor: Colors.white,
                                    fontSize: 16.0,
                                  );
                                }
                              },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dialogHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: goldColor.withOpacity(.14),
            border: Border.all(color: goldColor.withOpacity(.22)),
          ),
          child: const Icon(Icons.groups_rounded, color: goldColor, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            languagesController.tr("CREATE_NEW"),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
              border: Border.all(color: Colors.white.withOpacity(.10)),
            ),
            child: Icon(
              Icons.close_rounded,
              color: Colors.white.withOpacity(.70),
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(.72),
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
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
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: goldColor.withOpacity(.14),
              ),
              child: const Icon(
                Icons.percent_rounded,
                color: goldColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => Text(
                  addCommsionGroupController.commitype.value.toString().isEmpty
                      ? languagesController.tr("COMMISSION_TYPE")
                      : addCommsionGroupController.commitype.value.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                        addCommsionGroupController.commitype.value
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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.30),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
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
                        addCommsionGroupController.commitype.value =
                            item["name"].toString();
                        addCommsionGroupController.commissiontype.value =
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

  Widget _cancelButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        addCommsionGroupController.amountController.clear();
        addCommsionGroupController.nameController.clear();
        addCommsionGroupController.commissiontype.value = "";
        addCommsionGroupController.commitype.value = "";
        Navigator.pop(context);
      },
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withOpacity(.08),
          border: Border.all(color: Colors.white.withOpacity(.10)),
        ),
        child: Center(
          child: Text(
            languagesController.tr("CANCEL"),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _createButton({required String title, required VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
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
              fontSize: 14,
              color: Color(0xff071B3B),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

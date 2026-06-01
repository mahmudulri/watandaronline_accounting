import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/controllers/change_status_controller.dart';
import 'package:watandaronline/controllers/delete_sub_reseller.dart';
import 'package:watandaronline/controllers/language_controller.dart';
import 'package:watandaronline/controllers/sub_reseller_controller.dart';
import 'package:watandaronline/controllers/subreseller_details_controller.dart';
import 'package:watandaronline/routes/routes.dart';
import 'package:watandaronline/screens/add_sub_reseller_screen.dart';
import 'package:watandaronline/services/subreseller_details_service.dart';
import 'package:watandaronline/utils/colors.dart';
import 'package:watandaronline/widgets/auth_textfield.dart';
import 'package:watandaronline/widgets/default_button.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../controllers/commission_group_controller.dart';
import '../controllers/set_commission_group_controller.dart';
import '../global controller/languages_controller.dart';
import '../screens/set_subreseller_pin.dart';
import '../widgets/myprofile_box_widget.dart';
import '../screens/change_balance_screen.dart';
import '../screens/change_sub_pass_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/update_sub_reseller_screen.dart';

class SubResellerScreen extends StatefulWidget {
  SubResellerScreen({super.key});

  @override
  State<SubResellerScreen> createState() => _SubResellerScreenState();
}

class _SubResellerScreenState extends State<SubResellerScreen> {
  final languagesController = Get.find<LanguagesController>();
  final subresellerController = Get.find<SubresellerController>();

  final box = GetStorage();

  TextEditingController searchController = TextEditingController();

  String search = "";

  @override
  Widget build(BuildContext context) {
    // subresellerController.fetchSubReseller();
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xff010E2A),
      appBar: AppBar(
        backgroundColor: const Color(0xff010E2A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,

        // leading: IconButton(
        //   onPressed: () => Get.back(),
        //   icon: const Icon(
        //     Icons.arrow_back_ios_new_rounded,
        //     color: Color(0xffF0B953),
        //     size: 20,
        //   ),
        // ),
        title: GestureDetector(
          onTap: () {
            // print(box.read("subresellerID"));
          },
          child: Text(
            languagesController.tr("SUB_RESELLER"),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: .3,
            ),
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              Container(
                height: 52,
                width: screenWidth,
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Container(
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
                              Icon(
                                Icons.search_rounded,
                                color: Colors.white.withOpacity(.55),
                                size: 22,
                              ),

                              const SizedBox(width: 8),

                              Expanded(
                                child: TextField(
                                  onChanged: (String? value) {
                                    setState(() {
                                      search = value.toString();
                                    });
                                  },
                                  controller: searchController,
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
                                      fontWeight: FontWeight.w400,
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

                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: () {
                          Get.toNamed(addsubresellerscreen);
                        },
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xffF0B953),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xffF0B953).withOpacity(.22),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              languagesController.tr("ADD_NEW"),
                              style: const TextStyle(
                                color: Color(0xff010E2A),
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Obx(
                () => subresellerController.isLoading.value == false
                    ? Container(
                        child:
                            subresellerController
                                .allsubresellerData
                                .value
                                .data!
                                .resellers
                                .isNotEmpty
                            ? SizedBox()
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      "assets/icons/empty.png",
                                      height: 80,
                                    ),
                                    Text(
                                      languagesController.tr("NO_DATA_FOUND"),
                                    ),
                                  ],
                                ),
                              ),
                      )
                    : SizedBox(),
              ),
              Expanded(
                child: Obx(
                  () => subresellerController.isLoading.value == false
                      ? ListView.separated(
                          separatorBuilder: (context, index) {
                            return SizedBox(height: 10);
                          },
                          itemCount: subresellerController
                              .allsubresellerData
                              .value
                              .data!
                              .resellers
                              .length,
                          itemBuilder: (context, index) {
                            final data = subresellerController
                                .allsubresellerData
                                .value
                                .data!
                                .resellers[index];
                            return dataBoxname(
                              wingetName: "wingetName",
                              catID: "catID",
                              resellerName: data.contactName,
                              phoneNumber: data.phone,
                              balance: data.balance,
                              code: data.code,
                              id: data.id.toString(),
                              status: data.status.toString(),
                              imagelink: data.profileImageUrl,
                              subResellerCommissionGroupId:
                                  data.subResellerCommissionGroupId,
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

class dataBoxname extends StatefulWidget {
  String? wingetName;
  String? catID;
  String? resellerName;
  String? phoneNumber;
  String? balance;
  String? loadbalance;
  String? code;
  String? country;
  String? province;
  String? districts;
  String id;
  String? status;
  String? imagelink;
  String? subResellerCommissionGroupId;

  dataBoxname({
    super.key,
    this.wingetName,
    this.catID,
    this.resellerName,
    this.phoneNumber,
    this.balance,
    this.loadbalance,
    this.code,
    this.country,
    this.province,
    this.districts,
    required this.id,
    this.status,
    this.imagelink,
    this.subResellerCommissionGroupId,
  });

  @override
  State<dataBoxname> createState() => _dataBoxnameState();
}

class _dataBoxnameState extends State<dataBoxname> {
  final detailsController = Get.find<SubresellerDetailsController>();
  final deleteSubResellerController = Get.find<DeleteSubResellerController>();
  final changeStatusController = Get.find<ChangeStatusController>();
  final languagesController = Get.find<LanguagesController>();
  final commissionlistController = Get.find<CommissionGroupController>();

  SetCommissionGroupController controller = Get.put(
    SetCommissionGroupController(),
  );

  final box = GetStorage();

  Color get _gold => const Color(0xffF0B953);
  Color get _dark => const Color(0xff010E2A);
  Color get _card1 => const Color(0xff0B2A66);
  Color get _card2 => const Color(0xff04163E);

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;

    return Theme(
      data: ThemeData(
        dividerColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_card1, _card2],
          ),
          border: Border.all(color: Colors.white.withOpacity(.08), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(.18),
              blurRadius: 14,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: ExpansionTile(
            onExpansionChanged: (bool expanding) {
              setState(() {});
              if (expanding) {
                detailsController.fetchSubResellerDetails(widget.id);
              } else {
                print('ExpansionTile collapsed');
              }
            },

            backgroundColor: Colors.transparent,
            collapsedBackgroundColor: Colors.transparent,
            iconColor: _gold,
            collapsedIconColor: _gold,
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            childrenPadding: EdgeInsets.zero,

            trailing: SizedBox(
              height: 40,
              width: 68,
              child: GestureDetector(
                onTap: () {
                  box.write("subresellerID", widget.id);
                  detailsController.fetchSubResellerDetails(widget.id);

                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        backgroundColor: Colors.transparent,
                        contentPadding: EdgeInsets.zero,
                        content: Container(
                          width: screenWidth - 45,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [_card1, _card2],
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(.08),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.35),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _actionRow(
                                  icon: Icons.power_settings_new_rounded,
                                  title: widget.status.toString() == "0"
                                      ? languagesController.tr("ACTIVE")
                                      : languagesController.tr("DEACTIVE"),
                                  trailing: CircleAvatar(
                                    radius: 7,
                                    backgroundColor:
                                        widget.status.toString() == "0"
                                        ? Colors.grey
                                        : const Color(0xff39D98A),
                                  ),
                                  onTap: () {
                                    changeStatusController.channgestatus(
                                      widget.id.toString(),
                                    );
                                    Navigator.pop(context);
                                  },
                                ),

                                _premiumDivider(),

                                _actionRow(
                                  icon: Icons.delete_rounded,
                                  title: languagesController.tr("DELETE"),
                                  iconColor: const Color(0xffFF5C5C),
                                  onTap: () {
                                    deleteSubResellerController.deletesub(
                                      widget.id.toString(),
                                    );
                                    Navigator.pop(context);
                                  },
                                ),

                                _premiumDivider(),

                                _actionRow(
                                  icon: Icons.group_rounded,
                                  title: languagesController.tr(
                                    "SET_COMMISSION_GROUP",
                                  ),
                                  onTap: () async {
                                    showModalBottomSheet(
                                      context: context,
                                      backgroundColor: Colors.transparent,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(24),
                                        ),
                                      ),
                                      builder: (context) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                  top: Radius.circular(24),
                                                ),
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [_card1, _card2],
                                            ),
                                          ),
                                          child: Obx(() {
                                            if (commissionlistController
                                                .isLoading
                                                .value) {
                                              return const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                      color: Color(0xffF0B953),
                                                    ),
                                              );
                                            }

                                            final groups =
                                                commissionlistController
                                                    .allgrouplist
                                                    .value
                                                    .data
                                                    ?.groups ??
                                                [];

                                            return ListView.builder(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              itemCount: groups.length,
                                              itemBuilder: (context, index) {
                                                final group = groups[index];

                                                return ListTile(
                                                  title: Text(
                                                    group.groupName ?? '',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  subtitle: Text(
                                                    "${group.amount} ${group.commissionType == 'percentage' ? '%' : ''}",
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withOpacity(.65),
                                                    ),
                                                  ),
                                                  trailing:
                                                      widget.subResellerCommissionGroupId
                                                              .toString() ==
                                                          group.id.toString()
                                                      ? const Icon(
                                                          Icons.check_circle,
                                                          color: Color(
                                                            0xff39D98A,
                                                          ),
                                                        )
                                                      : null,
                                                  onTap: () async {
                                                    Navigator.pop(context);
                                                    await controller.setgroup(
                                                      widget.id.toString(),
                                                      group.id.toString(),
                                                    );
                                                  },
                                                );
                                              },
                                            );
                                          }),
                                        );
                                      },
                                    );
                                  },
                                ),

                                _premiumDivider(),

                                _actionRow(
                                  icon: Icons.key_rounded,
                                  title: languagesController.tr("SET_PIN"),
                                  onTap: () {
                                    Get.to(
                                      () => SetSubresellerPin(
                                        subID: widget.id.toString(),
                                      ),
                                    );
                                  },
                                ),

                                _premiumDivider(),

                                _actionRow(
                                  icon: Icons.password_rounded,
                                  title: languagesController.tr("SET_PASSWORD"),
                                  onTap: () {
                                    Get.to(
                                      () => ChangeSubPasswordScreen(
                                        subID: widget.id.toString(),
                                      ),
                                    );
                                  },
                                ),

                                _premiumDivider(),

                                _actionRow(
                                  icon: Icons.edit_rounded,
                                  title: languagesController.tr(
                                    "CHANGE_BALANCE",
                                  ),
                                  onTap: () {
                                    Get.to(
                                      () => ChangeBalanceScreen(
                                        subID: widget.id.toString(),
                                      ),
                                    );
                                    print(widget.id.toString());
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: _gold,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: _gold.withOpacity(.22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      languagesController.tr("ACTION"),
                      style: TextStyle(
                        color: _dark,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            title: Row(
              children: [
                widget.imagelink != null && widget.imagelink!.isNotEmpty
                    ? Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(.10),
                          ),
                          image: DecorationImage(
                            image: NetworkImage(widget.imagelink!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    : Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(.08),
                          border: Border.all(
                            color: Colors.white.withOpacity(.10),
                          ),
                        ),
                        child: Icon(Icons.person, color: _gold, size: 22),
                      ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.resellerName ?? "-",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.phoneNumber ?? "-",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(.60),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 95),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        languagesController.tr("BALANCE"),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withOpacity(.55),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "${widget.balance ?? ''} ${widget.code ?? ''}".trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: _gold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Container(
                  height: 30,
                  width: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.08),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(.08)),
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: _gold,
                  ),
                ),
              ],
            ),

            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  children: [
                    Divider(thickness: 1, color: Colors.white.withOpacity(.08)),

                    Obx(
                      () => detailsController.isLoading.value == false
                          ? Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      _statBox(
                                        title: languagesController.tr(
                                          "TODAY_ORDER",
                                        ),
                                        value: detailsController
                                            .allsubresellerDetailsData
                                            .value
                                            .data!
                                            .reseller!
                                            .todayOrders
                                            .toString(),
                                      ),
                                      const SizedBox(height: 8),
                                      _statBox(
                                        title: languagesController.tr(
                                          "TOTAL_ORDER",
                                        ),
                                        value: detailsController
                                            .allsubresellerDetailsData
                                            .value
                                            .data!
                                            .reseller!
                                            .totalOrders
                                            .toString(),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Column(
                                    children: [
                                      _statBox(
                                        title: languagesController.tr(
                                          "TOTAL_SALE",
                                        ),
                                        value: detailsController
                                            .allsubresellerDetailsData
                                            .value
                                            .data!
                                            .reseller!
                                            .todaySale
                                            .toString(),
                                      ),
                                      const SizedBox(height: 8),
                                      _statBox(
                                        title: languagesController.tr(
                                          "TOTAL_PROFIT",
                                        ),
                                        value: detailsController
                                            .allsubresellerDetailsData
                                            .value
                                            .data!
                                            .reseller!
                                            .totalProfit
                                            .toString(),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Column(
                                    children: [
                                      _statBox(
                                        title: languagesController.tr(
                                          "TODAY_SALE",
                                        ),
                                        value: detailsController
                                            .allsubresellerDetailsData
                                            .value
                                            .data!
                                            .reseller!
                                            .todaySale
                                            .toString(),
                                      ),
                                      const SizedBox(height: 8),
                                      _statBox(
                                        title: languagesController.tr(
                                          "TODAY_PROFIT",
                                        ),
                                        value: detailsController
                                            .allsubresellerDetailsData
                                            .value
                                            .data!
                                            .reseller!
                                            .todayProfit
                                            .toString(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : const Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: Color(0xffF0B953),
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
  }

  Widget _premiumDivider() {
    return Divider(
      thickness: 1,
      height: 18,
      color: Colors.white.withOpacity(.08),
    );
  }

  Widget _actionRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(.07),
              border: Border.all(color: Colors.white.withOpacity(.08)),
            ),
            child: Icon(icon, color: iconColor ?? _gold, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _statBox({required String title, required String value}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(.08)),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(.65),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _gold,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

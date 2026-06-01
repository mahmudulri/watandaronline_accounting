import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:watandaronline/widgets/auth_textfield.dart';
import 'package:watandaronline/widgets/default_button.dart';

import '../controllers/add_sub_reseller_controller.dart';
import '../controllers/commission_group_controller.dart';
import '../controllers/country_list_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/district_controller.dart';
import '../controllers/province_controller.dart';
import '../global controller/languages_controller.dart';

import '../utils/colors.dart';
import '../widgets/custom_text.dart';
import '../widgets/drawer.dart';

class AddSubResellerScreen extends StatefulWidget {
  const AddSubResellerScreen({super.key});

  @override
  State<AddSubResellerScreen> createState() => _AddSubResellerScreenState();
}

class _AddSubResellerScreenState extends State<AddSubResellerScreen> {
  File? _selectedImage;

  Future<void> _pickImage() async {
    await addSubResellerController.uploadImage();

    if (addSubResellerController.imageFile != null) {
      setState(() {
        _selectedImage = addSubResellerController.imageFile;
      });
    }
  }

  final box = GetStorage();

  final LanguagesController languagesController = Get.put(
    LanguagesController(),
  );
  final AddSubResellerController addSubResellerController = Get.put(
    AddSubResellerController(),
  );

  final CountryListController countryListController = Get.put(
    CountryListController(),
  );

  final ProvinceController provinceController = Get.put(ProvinceController());

  final DistrictController districtController = Get.put(DistrictController());

  String selected_comissiongroup = "Select Comission Group";

  String selected_country = "Select Country";

  String selected_province = "Select Province";

  String selected_district = "Select District";

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final dashboardController = Get.find<DashboardController>();

  CommissionGroupController commissionlistController = Get.put(
    CommissionGroupController(),
  );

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
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: const Color(0xff010E2A),
        appBar: AppBar(
          backgroundColor: const Color(0xff010E2A),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,

          leading: IconButton(
            onPressed: () {
              // historyController.finalList.clear();
              // historyController.initialpage = 1;
              Get.back();
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xffF0B953),
              size: 20,
            ),
          ),

          title: Text(
            languagesController.tr("ADD_NEW_SUBRESELLER"),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: .3,
            ),
          ),
        ),
        resizeToAvoidBottomInset: false,
        key: _scaffoldKey,
        body: Container(
          height: screenHeight,
          width: screenWidth,
          child: Column(
            children: [
              Obx(
                () => Center(
                  child: GestureDetector(
                    onTap: () async {
                      await addSubResellerController.uploadImage();
                      _selectedImage = addSubResellerController.imageFile;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xffF0B953),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xffF0B953).withOpacity(.18),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: const Color(0xff04163E),

                        child:
                            addSubResellerController.selectedImagePath.value ==
                                ""
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    height: 42,
                                    width: 42,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(.08),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(.08),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.cloud_upload_rounded,
                                      color: Color(0xffF0B953),
                                      size: 22,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    languagesController.tr("UPLOAD_PHOTO"),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(.75),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            : ClipOval(
                                child: Image.file(
                                  addSubResellerController.imageFile!,
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: ListView(
                    padding: EdgeInsets.all(0),
                    children: [
                      Text(
                        languagesController.tr("FULL_NAME"),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 5),
                      AuthTextField(
                        hintText: languagesController.tr(
                          "ADD_FIRST_AND_LAST_NAME",
                        ),
                        hintColor: Colors.grey.shade600,
                        controller:
                            addSubResellerController.resellerNameController,
                      ),
                      SizedBox(height: 5),
                      Text(
                        languagesController.tr("CONTACT_NAME"),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 5),
                      AuthTextField(
                        hintText: languagesController.tr("CONTACT_NAME"),
                        hintColor: Colors.grey.shade600,
                        controller:
                            addSubResellerController.contactNameController,
                      ),
                      SizedBox(height: 5),
                      Text(
                        languagesController.tr("PHONE_NUMBER"),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 7),
                      AuthTextField(
                        hintText: languagesController.tr("ENTER_PHONE_NUMBER"),
                        hintColor: Colors.grey.shade600,
                        controller: addSubResellerController.phoneController,
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          Text(
                            languagesController.tr("EMAIL"),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: screenHeight * 0.020,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            "(${languagesController.tr("OPTIONAL")})",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: screenHeight * 0.015,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      AuthTextField(
                        hintText: languagesController.tr("ENTER_EMAIL_ADDRESS"),
                        hintColor: Colors.grey.shade600,
                        controller: addSubResellerController.emailController,
                      ),
                      SizedBox(height: 5),
                      Text(
                        languagesController.tr("COMMISSION_GROUP"),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 5),
                      Container(
                        height: 58,
                        width: screenWidth,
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
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Obx(() {
                              final List<dynamic> groups =
                                  (commissionlistController
                                          .allgrouplist
                                          .value
                                          .data
                                          ?.groups
                                      as List?) ??
                                  <dynamic>[];

                              return DropdownButtonFormField<String>(
                                isExpanded: true,

                                dropdownColor: const Color(0xff04163E),

                                alignment:
                                    box.read("language").toString() != "Fa"
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,

                                value:
                                    addSubResellerController
                                        .groupId
                                        .value
                                        .isEmpty
                                    ? null
                                    : addSubResellerController.groupId.value,

                                items: groups.map<DropdownMenuItem<String>>((
                                  g,
                                ) {
                                  final String idStr = ((g?.id) ?? '')
                                      .toString();
                                  final String name = ((g?.groupName) ?? '')
                                      .toString();

                                  return DropdownMenuItem<String>(
                                    value: idStr,
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }).toList(),

                                onChanged: (value) {
                                  if (value == null) return;

                                  dynamic picked;

                                  for (final g in groups) {
                                    if (((g?.id) ?? '').toString() == value) {
                                      picked = g;
                                      break;
                                    }
                                  }

                                  picked ??= groups.isNotEmpty
                                      ? groups.first
                                      : null;

                                  addSubResellerController.groupId.value =
                                      value;

                                  selected_comissiongroup =
                                      ((picked?.groupName) ?? '').toString();
                                },

                                hint: Text(
                                  selected_comissiongroup,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white.withOpacity(.55),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),

                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                ),

                                icon: Container(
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
                                  child: const Center(
                                    child: Icon(
                                      FontAwesomeIcons.chevronDown,
                                      color: Color(0xffF0B953),
                                      size: 13,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        languagesController.tr("COUNTRY_OF_RESIDENCE"),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 7),
                      Container(
                        height: 58,
                        width: screenWidth,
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
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Obx(() {
                              final countries =
                                  countryListController
                                      .allcountryListData
                                      .value
                                      .data
                                      ?.countries ??
                                  <dynamic>[];

                              return DropdownButtonFormField<String>(
                                isExpanded: true,
                                dropdownColor: const Color(0xff04163E),

                                alignment:
                                    box.read("language").toString() != "Fa"
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,

                                value:
                                    addSubResellerController
                                        .countryId
                                        .value
                                        .isEmpty
                                    ? null
                                    : addSubResellerController.countryId.value,

                                items: countries.map<DropdownMenuItem<String>>((
                                  c,
                                ) {
                                  final String idStr = ((c?.id) ?? '')
                                      .toString();
                                  final String name = ((c?.countryName) ?? '')
                                      .toString();
                                  final String flagUrl =
                                      ((c?.countryFlagImageUrl) ?? '')
                                          .toString();

                                  return DropdownMenuItem<String>(
                                    value: idStr,
                                    child: Row(
                                      children: [
                                        if (flagUrl.isNotEmpty)
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: Image.network(
                                              flagUrl,
                                              height: 24,
                                              width: 36,
                                              fit: BoxFit.cover,
                                            ),
                                          ),

                                        const SizedBox(width: 10),

                                        Expanded(
                                          child: Text(
                                            name,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),

                                selectedItemBuilder: (context) {
                                  return countries.map<Widget>((c) {
                                    final String name = ((c?.countryName) ?? '')
                                        .toString();

                                    return Align(
                                      alignment:
                                          box.read("language").toString() !=
                                              "Fa"
                                          ? Alignment.centerLeft
                                          : Alignment.centerRight,
                                      child: Text(
                                        name,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList();
                                },

                                onChanged: (value) {
                                  if (value == null) return;

                                  dynamic picked;

                                  for (final c in countries) {
                                    if (((c?.id) ?? '').toString() == value) {
                                      picked = c;
                                      break;
                                    }
                                  }

                                  picked ??= countries.isNotEmpty
                                      ? countries.first
                                      : null;

                                  addSubResellerController.countryId.value =
                                      value;

                                  selected_country =
                                      ((picked?.countryName) ?? '').toString();
                                },

                                hint: Text(
                                  selected_country,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white.withOpacity(.55),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),

                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                ),

                                icon: Container(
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
                                  child: const Center(
                                    child: Icon(
                                      FontAwesomeIcons.chevronDown,
                                      color: Color(0xffF0B953),
                                      size: 13,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        languagesController.tr("PROVINCE"),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 5),
                      Container(
                        height: 58,
                        width: screenWidth,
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
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Obx(() {
                              final provinces =
                                  provinceController
                                      .allprovincelist
                                      .value
                                      .data
                                      ?.provinces ??
                                  <dynamic>[];

                              return DropdownButtonFormField<String>(
                                isExpanded: true,
                                dropdownColor: const Color(0xff04163E),

                                alignment:
                                    box.read("language").toString() != "Fa"
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,

                                value:
                                    addSubResellerController
                                        .provinceId
                                        .value
                                        .isEmpty
                                    ? null
                                    : addSubResellerController.provinceId.value,

                                items: provinces.map<DropdownMenuItem<String>>((
                                  p,
                                ) {
                                  final String idStr = ((p?.id) ?? '')
                                      .toString();
                                  final String name = ((p?.provinceName) ?? '')
                                      .toString();

                                  return DropdownMenuItem<String>(
                                    value: idStr,
                                    child: Text(
                                      name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }).toList(),

                                selectedItemBuilder: (context) {
                                  return provinces.map<Widget>((p) {
                                    final String name =
                                        ((p?.provinceName) ?? '').toString();

                                    return Align(
                                      alignment:
                                          box.read("language").toString() !=
                                              "Fa"
                                          ? Alignment.centerLeft
                                          : Alignment.centerRight,
                                      child: Text(
                                        name,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList();
                                },

                                onChanged: (value) {
                                  if (value == null) return;

                                  dynamic picked;

                                  for (final p in provinces) {
                                    if (((p?.id) ?? '').toString() == value) {
                                      picked = p;
                                      break;
                                    }
                                  }

                                  picked ??= provinces.isNotEmpty
                                      ? provinces.first
                                      : null;

                                  addSubResellerController.provinceId.value =
                                      value;

                                  selected_province =
                                      ((picked?.provinceName) ?? '').toString();
                                },

                                hint: Text(
                                  selected_province,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white.withOpacity(.55),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),

                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                ),

                                icon: Container(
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
                                  child: const Center(
                                    child: Icon(
                                      FontAwesomeIcons.chevronDown,
                                      color: Color(0xffF0B953),
                                      size: 13,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),

                      SizedBox(height: 5),
                      Text(
                        languagesController.tr("DISTRICT"),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 5),
                      Container(
                        height: 58,
                        width: screenWidth,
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
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Obx(() {
                              final districts =
                                  districtController
                                      .alldistrictList
                                      .value
                                      .data
                                      ?.districts ??
                                  <dynamic>[];

                              return DropdownButtonFormField<String>(
                                isExpanded: true,
                                dropdownColor: const Color(0xff04163E),

                                alignment:
                                    box.read("language").toString() != "Fa"
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,

                                value:
                                    addSubResellerController
                                        .districtID
                                        .value
                                        .isEmpty
                                    ? null
                                    : addSubResellerController.districtID.value,

                                items: districts.map<DropdownMenuItem<String>>((
                                  d,
                                ) {
                                  final String idStr = ((d?.id) ?? '')
                                      .toString();
                                  final String name = ((d?.districtName) ?? '')
                                      .toString();

                                  return DropdownMenuItem<String>(
                                    value: idStr,
                                    child: Text(
                                      name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }).toList(),

                                selectedItemBuilder: (context) {
                                  return districts.map<Widget>((d) {
                                    final String name =
                                        ((d?.districtName) ?? '').toString();

                                    return Align(
                                      alignment:
                                          box.read("language").toString() !=
                                              "Fa"
                                          ? Alignment.centerLeft
                                          : Alignment.centerRight,
                                      child: Text(
                                        name,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList();
                                },

                                onChanged: (value) {
                                  if (value == null) return;

                                  dynamic picked;

                                  for (final d in districts) {
                                    if (((d?.id) ?? '').toString() == value) {
                                      picked = d;
                                      break;
                                    }
                                  }

                                  picked ??= districts.isNotEmpty
                                      ? districts.first
                                      : null;

                                  addSubResellerController.districtID.value =
                                      value;

                                  selected_district =
                                      ((picked?.districtName) ?? '').toString();
                                },

                                hint: Text(
                                  selected_district,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white.withOpacity(.55),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),

                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                ),

                                icon: Container(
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
                                  child: const Center(
                                    child: Icon(
                                      FontAwesomeIcons.chevronDown,
                                      color: Color(0xffF0B953),
                                      size: 13,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        languagesController.tr("DESIRED_CURRENCY"),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: screenHeight * 0.020,
                        ),
                      ),
                      SizedBox(height: 7),
                      Container(
                        height: 58,
                        width: screenWidth,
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
                                child: const Center(
                                  child: Icon(
                                    Icons.currency_exchange_rounded,
                                    color: Color(0xffF0B953),
                                    size: 18,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  "${box.read("currencyName")} (${box.read("currency_code")})",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              Container(
                                height: 36,
                                width: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(.04),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(.08),
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xff39D98A),
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 10),
                      // -------------------- Identity Attachment (Optional) --------------------
                      Row(
                        children: [
                          KText(
                            text: languagesController.tr("IDENTITY_ATTACHMENT"),
                            color: Colors.grey.shade600,
                            fontSize: screenHeight * 0.020,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "(${languagesController.tr("OPTIONAL")})",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: screenHeight * 0.015,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Obx(() {
                        final hasImage = addSubResellerController
                            .selectedIdentityPath
                            .value
                            .isNotEmpty;

                        return GestureDetector(
                          onTap: () async {
                            await addSubResellerController
                                .uploadIdentityAttachment();
                            setState(() {});
                          },
                          child: Container(
                            height: 130,
                            width: double.infinity,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.white.withOpacity(.04),
                              border: Border.all(
                                color: const Color(0xffF0B953).withOpacity(.35),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: hasImage
                                  ? Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.file(
                                          File(
                                            addSubResellerController
                                                .selectedIdentityPath
                                                .value,
                                          ),
                                          fit: BoxFit.cover,
                                        ),

                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: () {
                                              addSubResellerController
                                                      .selectedIdentityPath
                                                      .value =
                                                  '';
                                              setState(() {});
                                            },
                                            child: Container(
                                              height: 32,
                                              width: 32,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.black.withOpacity(
                                                  .55,
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.close_rounded,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: const Color(0xff04163E),
                                      ),
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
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
                                                Icons.cloud_upload_rounded,
                                                color: Color(0xffF0B953),
                                                size: 22,
                                              ),
                                            ),

                                            const SizedBox(height: 8),

                                            KText(
                                              text: languagesController.tr(
                                                "TAP_TO_UPLOAD_IDENTITY_IMAGE",
                                              ),
                                              color: Colors.white.withOpacity(
                                                .70,
                                              ),
                                              fontSize: screenHeight * 0.015,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        );
                      }),

                      SizedBox(height: 12),

                      // -------------------- Extra Optional Proof (Optional) --------------------
                      Row(
                        children: [
                          KText(
                            text: languagesController.tr("EXTRA_PROOF"),
                            color: Colors.grey.shade600,
                            fontSize: screenHeight * 0.020,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "(${languagesController.tr("OPTIONAL")})",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: screenHeight * 0.015,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),

                      Obx(() {
                        final hasImage = addSubResellerController
                            .selectedExtraProofPath
                            .value
                            .isNotEmpty;

                        return GestureDetector(
                          onTap: () async {
                            await addSubResellerController
                                .uploadExtraOptionalProof();
                            setState(() {});
                          },
                          child: Container(
                            height: 130,
                            width: double.infinity,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.white.withOpacity(.04),
                              border: Border.all(
                                color: const Color(0xffF0B953).withOpacity(.35),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(.12),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: hasImage
                                  ? Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.file(
                                          File(
                                            addSubResellerController
                                                .selectedExtraProofPath
                                                .value,
                                          ),
                                          fit: BoxFit.cover,
                                        ),

                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: () {
                                              addSubResellerController
                                                      .selectedExtraProofPath
                                                      .value =
                                                  '';
                                              setState(() {});
                                            },
                                            child: Container(
                                              height: 32,
                                              width: 32,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.black.withOpacity(
                                                  .55,
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.close_rounded,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: const Color(0xff04163E),
                                      ),
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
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
                                                Icons.cloud_upload_rounded,
                                                color: Color(0xffF0B953),
                                                size: 22,
                                              ),
                                            ),

                                            const SizedBox(height: 8),

                                            KText(
                                              text: languagesController.tr(
                                                "TAP_TO_UPLOAD_EXTRA_PROOF",
                                              ),
                                              color: Colors.white.withOpacity(
                                                .70,
                                              ),
                                              fontSize: screenHeight * 0.015,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        );
                      }),
                      SizedBox(height: 10),

                      SizedBox(height: 10),
                      Obx(
                        () => DefaultButton(
                          buttonName:
                              addSubResellerController.isLoading.value == false
                              ? languagesController.tr("ADD_NOW")
                              : languagesController.tr("PLEASE_WAIT"),
                          onPressed: () {
                            // print(addSubResellerController.resellerNameController.text);
                            // print(addSubResellerController.contactNameController.text);
                            // print(addSubResellerController.emailController.text);
                            // print(addSubResellerController.countryId);
                            // print(addSubResellerController.provinceId);
                            // print(addSubResellerController.districtID);

                            if (addSubResellerController
                                    .resellerNameController
                                    .text
                                    .isEmpty ||
                                addSubResellerController
                                    .contactNameController
                                    .text
                                    .isEmpty ||
                                addSubResellerController
                                    .phoneController
                                    .text
                                    .isEmpty) {
                              Fluttertoast.showToast(
                                msg: languagesController.tr(
                                  "FILL_DATA_CORRECTLY",
                                ),
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                                timeInSecForIosWeb: 1,
                                backgroundColor: Colors.black,
                                textColor: Colors.white,
                                fontSize: 16.0,
                              );
                            } else {
                              addSubResellerController.addNow();
                              print("ok");
                            }
                          },
                        ),
                      ),
                      SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

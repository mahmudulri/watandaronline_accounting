import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:watandaronline/controllers/currency_controller_new.dart';

import '../controllers/country_list_controller.dart';
import '../controllers/district_controller.dart';
import '../controllers/province_controller.dart';
import '../controllers/sign_up_controller.dart';
import '../global controller/languages_controller.dart';
import '../models/currency_model.dart';

class SignUpScreen extends StatefulWidget {
  SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final languagesController = Get.find<LanguagesController>();

  final CountryListController countryListController = Get.put(
    CountryListController(),
  );
  final ProvinceController provinceController = Get.put(ProvinceController());
  final DistrictController districtController = Get.put(DistrictController());
  final CurrencyController currencyController = Get.put(CurrencyController());
  final SignUpController signUpController = Get.put(SignUpController());

  final box = GetStorage();

  String selectedCountry = "";
  String selectedProvince = "";
  String selectedDistrict = "";

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    countryListController.fetchCountryData();
    districtController.fetchDistrict();
    provinceController.fetchProvince();
    currencyController.fetchCurrency();
  }

  bool get isFa => box.read("language").toString() == "Fa";

  Alignment get fieldAlignment =>
      isFa ? Alignment.centerRight : Alignment.centerLeft;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xff020B1A),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        toolbarHeight: 0,
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [Color(0xff0A2A5E), Color(0xff041230), Color(0xff020B1A)],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ListView(
            physics: BouncingScrollPhysics(),
            children: [
              const SizedBox(height: 18),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 26,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xff081941).withOpacity(.93),
                      const Color(0xff030C23).withOpacity(.97),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: const Color(0xff326EDC).withOpacity(.22),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.48),
                      blurRadius: 55,
                      offset: const Offset(0, 22),
                    ),
                    BoxShadow(
                      color: const Color(0xff1450C8).withOpacity(.14),
                      blurRadius: 80,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xff061437).withOpacity(.82),
                              border: Border.all(
                                color: const Color(0xff3269D2).withOpacity(.34),
                              ),
                            ),
                            child: Icon(
                              isFa
                                  ? Icons.arrow_forward_rounded
                                  : Icons.arrow_back_rounded,
                              color: const Color(0xffA0C3FF),
                              size: 21,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            languagesController.tr("SIGN_UP"),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.rubik(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(
                                  color: const Color(
                                    0xff4A9CFF,
                                  ).withOpacity(.35),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 42),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      languagesController.tr("SIGN_UP_TITLE"),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.rubik(
                        color: const Color(0xffA0C3FF).withOpacity(.75),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    _sectionTitle(title: languagesController.tr("FULL_NAME")),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.resellerNameController,
                      hintText: languagesController.tr("ENTER_YOUR_FULL_NAME"),
                      icon: Icons.person_outline_rounded,
                    ),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("CONTACT_NAME"),
                    ),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.contactNameController,
                      hintText: languagesController.tr("ENTER_CONTACT_NAME"),
                      icon: Icons.badge_outlined,
                    ),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("PHONE_NUMBER"),
                    ),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.phoneController,
                      hintText: languagesController.tr("ENTER_PHONE_NUMBER"),
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("EMAIL"),
                      optional: true,
                    ),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.emailController,
                      hintText: languagesController.tr("EMAIL_ADDRESS"),
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 14),

                    _sectionTitle(title: languagesController.tr("CURRENCY")),
                    const SizedBox(height: 8),
                    _currencyDropdown(screenHeight),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("COUNTRY_OF_RESIDENCE"),
                    ),
                    const SizedBox(height: 8),
                    _countryDropdown(screenHeight),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("PROVINCE"),
                      optional: true,
                    ),
                    const SizedBox(height: 8),
                    _provinceDropdown(screenHeight),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("DISTRICT"),
                      optional: true,
                    ),
                    const SizedBox(height: 8),
                    _districtDropdown(screenHeight),

                    const SizedBox(height: 24),

                    Obx(
                      () => Center(
                        child: GestureDetector(
                          onTap: () async {
                            await signUpController.uploadImage();
                            setState(() {});
                          },
                          child: DottedBorder(
                            color: const Color(0xff3269D2).withOpacity(.55),
                            strokeWidth: 1.6,
                            dashPattern: const [7, 4],
                            borderType: BorderType.Circle,
                            child: Container(
                              height: 112,
                              width: 112,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xff061437).withOpacity(.72),
                              ),
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: const Color(0xff08163A),
                                child:
                                    signUpController
                                        .selectedImagePath
                                        .value
                                        .isEmpty
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            "assets/icons/upload_image.png",
                                            height: 30,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            languagesController.tr(
                                              "UPLOAD_PHOTO",
                                            ),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.rubik(
                                              color: const Color(
                                                0xffA0C3FF,
                                              ).withOpacity(.72),
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      )
                                    : ClipOval(
                                        child: Image.file(
                                          signUpController.imageFile!,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    _sectionTitle(
                      title: languagesController.tr("IDENTITY_ATTACHMENT"),
                      optional: true,
                    ),
                    const SizedBox(height: 10),
                    _premiumUploadBox(
                      height: 120,
                      hasImage: signUpController
                          .selectedIdentityPath
                          .value
                          .isNotEmpty,
                      imagePath: signUpController.selectedIdentityPath.value,
                      emptyText: languagesController.tr(
                        "TAP_TO_UPLOAD_IDENTITY_IMAGE",
                      ),
                      onTap: () async {
                        await signUpController.uploadIdentityAttachment();
                        setState(() {});
                      },
                      onRemove: () {
                        signUpController.selectedIdentityPath.value = '';
                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 16),

                    _sectionTitle(
                      title: languagesController.tr("EXTRA_PROOF"),
                      optional: true,
                    ),
                    const SizedBox(height: 10),
                    _premiumUploadBox(
                      height: 120,
                      hasImage: signUpController
                          .selectedExtraProofPath
                          .value
                          .isNotEmpty,
                      imagePath: signUpController.selectedExtraProofPath.value,
                      emptyText: languagesController.tr(
                        "TAP_TO_UPLOAD_EXTRA_PROOF",
                      ),
                      onTap: () async {
                        await signUpController.uploadExtraOptionalProof();
                        setState(() {});
                      },
                      onRemove: () {
                        signUpController.selectedExtraProofPath.value = '';
                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 16),

                    _sectionTitle(
                      title: languagesController.tr("ENTER_YOUR_PIN"),
                      optional: true,
                    ),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.pinController,
                      hintText: languagesController.tr("NEW_PIN"),
                      icon: Icons.pin_outlined,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("CONFIRM_PIN"),
                      optional: true,
                    ),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.confirmPinController,
                      hintText: languagesController.tr("CONFIRM_PIN"),
                      icon: Icons.verified_user_outlined,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 14),

                    _sectionTitle(title: languagesController.tr("PASSWORD")),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.passwordController,
                      hintText: languagesController.tr("PASSWORD"),
                      icon: Icons.lock_outline_rounded,
                      obscureText: !isPasswordVisible,
                      suffix: GestureDetector(
                        onTap: () {
                          setState(() {
                            isPasswordVisible = !isPasswordVisible;
                          });
                        },
                        child: Icon(
                          isPasswordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: const Color(0xff649BE6).withOpacity(.68),
                          size: 21,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    _sectionTitle(
                      title: languagesController.tr("CONFIRM_PASSWORD"),
                    ),
                    const SizedBox(height: 8),
                    _premiumTextField(
                      controller: signUpController.confirmPassController,
                      hintText: languagesController.tr("CONFIRM_PASSWORD"),
                      icon: Icons.lock_reset_outlined,
                      obscureText: !isConfirmPasswordVisible,
                      suffix: GestureDetector(
                        onTap: () {
                          setState(() {
                            isConfirmPasswordVisible =
                                !isConfirmPasswordVisible;
                          });
                        },
                        child: Icon(
                          isConfirmPasswordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: const Color(0xff649BE6).withOpacity(.68),
                          size: 21,
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    Obx(
                      () => GestureDetector(
                        onTap: () async {
                          if (signUpController.isLoading.value) {
                            return;
                          }

                          final err = signUpController.validateInputs();

                          if (err != null) {
                            Get.snackbar(
                              languagesController.tr("INVALID_INPUT"),
                              err,
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                            return;
                          }

                          await signUpController.registernow();
                        },
                        child: Container(
                          height: 55,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xff4A6CF7), Color(0xff7C3AED)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xff5050F0).withOpacity(.42),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: const Color(0xff6432E6).withOpacity(.24),
                                blurRadius: 42,
                                offset: const Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              signUpController.isLoading.value
                                  ? languagesController.tr("PLEASE_WAIT")
                                  : languagesController.tr("SIGN_UP"),
                              style: GoogleFonts.rubik(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                                letterSpacing: .4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            languagesController.tr("ALREADY_REGISTERED"),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.rubik(
                              color: const Color(0xffA0C3FF).withOpacity(.75),
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Text(
                            languagesController.tr("SIGN_IN"),
                            style: GoogleFonts.rubik(
                              color: const Color(0xffF5A623),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle({required String title, bool optional = false}) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: GoogleFonts.rubik(
              color: const Color(0xffD0E0FF),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (optional) ...[
          const SizedBox(width: 8),
          Text(
            "(${languagesController.tr("OPTIONAL")})",
            style: GoogleFonts.rubik(
              color: const Color(0xffA0C3FF).withOpacity(.62),
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }

  Widget _premiumTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffix,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xff061437).withOpacity(.82),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xff3269D2).withOpacity(.34)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff2864DC).withOpacity(.08),
            blurRadius: 18,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(icon, color: const Color(0xff649BE6).withOpacity(.72), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              cursorColor: const Color(0xff4A9CFF),
              textAlign: isFa ? TextAlign.right : TextAlign.left,
              style: GoogleFonts.rubik(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                border: InputBorder.none,
                isDense: true,
                hintStyle: GoogleFonts.rubik(
                  color: const Color(0xff789FE0).withOpacity(.55),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          if (suffix != null) ...[
            const SizedBox(width: 8),
            suffix,
            const SizedBox(width: 14),
          ] else
            const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _dropdownWrapper({required Widget child}) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xff061437).withOpacity(.82),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xff3269D2).withOpacity(.34)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff2864DC).withOpacity(.08),
            blurRadius: 18,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      child: SizedBox(height: 56, child: Center(child: child)),
    );
  }

  Widget _dropdownIcon() {
    return CircleAvatar(
      backgroundColor: const Color(0xff4A6CF7).withOpacity(.85),
      radius: 16,
      child: const FaIcon(
        FontAwesomeIcons.chevronDown,
        color: Colors.white,
        size: 14,
      ),
    );
  }

  TextStyle _dropdownTextStyle(double screenHeight) {
    return GoogleFonts.rubik(
      fontSize: screenHeight * 0.018,
      color: const Color(0xffD0E0FF),
      fontWeight: FontWeight.w500,
    );
  }

  Widget _currencyDropdown(double screenHeight) {
    return _dropdownWrapper(
      child: Obx(() {
        final List<Currency> currencies =
            currencyController.allcurrency.value.data?.currencies ??
            <Currency>[];

        final List<Currency> usable = currencies
            .where((c) => c.id != null)
            .toList();

        final String? currentValue = signUpController.currencyId.value.isEmpty
            ? null
            : signUpController.currencyId.value;

        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: const Color(0xff081941),
            icon: _dropdownIcon(),

            hint: Align(
              alignment: fieldAlignment,
              child: Text(
                languagesController.tr("CURRENCY"),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.rubik(
                  color: const Color(0xff789FE0).withOpacity(.55),
                  fontSize: 14,
                  height: 1.0,
                ),
              ),
            ),

            selectedItemBuilder: (context) {
              return usable.map<Widget>((Currency c) {
                final String symbol = (c.symbol ?? '').trim();
                final String code = (c.code ?? '').trim();
                final String label = symbol.isNotEmpty ? symbol : code;

                return Align(
                  alignment: fieldAlignment,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _dropdownTextStyle(
                      screenHeight,
                    ).copyWith(height: 1.0),
                  ),
                );
              }).toList();
            },

            items: usable.map<DropdownMenuItem<String>>((Currency c) {
              final String idStr = (c.id ?? 0).toString();
              final String symbol = (c.symbol ?? '').trim();
              final String code = (c.code ?? '').trim();
              final String label = symbol.isNotEmpty ? symbol : code;

              return DropdownMenuItem<String>(
                value: idStr,
                child: Align(
                  alignment: fieldAlignment,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _dropdownTextStyle(
                      screenHeight,
                    ).copyWith(height: 1.0),
                  ),
                ),
              );
            }).toList(),

            onChanged: (String? value) {
              if (value == null) return;
              signUpController.currencyId.value = value;
            },
          ),
        );
      }),
    );
  }

  Widget _countryDropdown(double screenHeight) {
    return _dropdownWrapper(
      child: Obx(() {
        final countries =
            countryListController.allcountryListData.value.data?.countries ??
            <dynamic>[];

        final String? currentValue = signUpController.countryId.value.isEmpty
            ? null
            : signUpController.countryId.value;

        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: const Color(0xff081941),
            icon: _dropdownIcon(),

            hint: Align(
              alignment: fieldAlignment,
              child: Text(
                selectedCountry.isEmpty
                    ? languagesController.tr("COUNTRY_OF_RESIDENCE")
                    : selectedCountry,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.rubik(
                  color: const Color(0xff789FE0).withOpacity(.55),
                  fontSize: 14,
                  height: 1.0,
                ),
              ),
            ),

            selectedItemBuilder: (context) {
              return countries.map<Widget>((c) {
                final String name = ((c?.countryName) ?? '').toString();

                return Align(
                  alignment: fieldAlignment,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _dropdownTextStyle(
                      screenHeight,
                    ).copyWith(height: 1.0),
                  ),
                );
              }).toList();
            },

            items: countries.map<DropdownMenuItem<String>>((c) {
              final String idStr = ((c?.id) ?? '').toString();
              final String name = ((c?.countryName) ?? '').toString();
              final String flagUrl = ((c?.countryFlagImageUrl) ?? '')
                  .toString();

              return DropdownMenuItem<String>(
                value: idStr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (flagUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          flagUrl,
                          height: 28,
                          width: 44,
                          fit: BoxFit.cover,
                        ),
                      ),

                    if (flagUrl.isNotEmpty) const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _dropdownTextStyle(
                          screenHeight,
                        ).copyWith(height: 1.0),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            onChanged: (String? value) {
              if (value == null) return;

              dynamic picked;
              for (final c in countries) {
                if (((c?.id) ?? '').toString() == value) {
                  picked = c;
                  break;
                }
              }

              signUpController.countryId.value = value;
              selectedCountry = ((picked?.countryName) ?? '').toString();
            },
          ),
        );
      }),
    );
  }

  Widget _provinceDropdown(double screenHeight) {
    return _dropdownWrapper(
      child: Obx(() {
        final provinces =
            provinceController.allprovincelist.value.data?.provinces ??
            <dynamic>[];

        final String? currentValue = signUpController.provinceId.value.isEmpty
            ? null
            : signUpController.provinceId.value;

        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: const Color(0xff081941),
            icon: _dropdownIcon(),

            hint: Align(
              alignment: fieldAlignment,
              child: Text(
                selectedProvince.isEmpty
                    ? languagesController.tr("PROVINCE")
                    : selectedProvince,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.rubik(
                  color: const Color(0xff789FE0).withOpacity(.55),
                  fontSize: 14,
                  height: 1.0,
                ),
              ),
            ),

            selectedItemBuilder: (context) {
              return provinces.map<Widget>((p) {
                final String name = ((p?.provinceName) ?? '').toString();

                return Align(
                  alignment: fieldAlignment,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _dropdownTextStyle(
                      screenHeight,
                    ).copyWith(height: 1.0),
                  ),
                );
              }).toList();
            },

            items: provinces.map<DropdownMenuItem<String>>((p) {
              final String idStr = ((p?.id) ?? '').toString();
              final String name = ((p?.provinceName) ?? '').toString();

              return DropdownMenuItem<String>(
                value: idStr,
                child: Align(
                  alignment: fieldAlignment,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _dropdownTextStyle(
                      screenHeight,
                    ).copyWith(height: 1.0),
                  ),
                ),
              );
            }).toList(),

            onChanged: (String? value) {
              if (value == null) return;

              dynamic picked;
              for (final p in provinces) {
                if (((p?.id) ?? '').toString() == value) {
                  picked = p;
                  break;
                }
              }

              signUpController.provinceId.value = value;
              selectedProvince = ((picked?.provinceName) ?? '').toString();
            },
          ),
        );
      }),
    );
  }

  Widget _districtDropdown(double screenHeight) {
    return _dropdownWrapper(
      child: Obx(() {
        final districts =
            districtController.alldistrictList.value.data?.districts ??
            <dynamic>[];

        final String? currentValue = signUpController.districtID.value.isEmpty
            ? null
            : signUpController.districtID.value;

        return DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            dropdownColor: const Color(0xff081941),
            icon: _dropdownIcon(),

            hint: Align(
              alignment: fieldAlignment,
              child: Text(
                selectedDistrict.isEmpty
                    ? languagesController.tr("DISTRICT")
                    : selectedDistrict,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.rubik(
                  color: const Color(0xff789FE0).withOpacity(.55),
                  fontSize: 14,
                  height: 1.0,
                ),
              ),
            ),

            selectedItemBuilder: (context) {
              return districts.map<Widget>((d) {
                final String name = ((d?.districtName) ?? '').toString();

                return Align(
                  alignment: fieldAlignment,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _dropdownTextStyle(
                      screenHeight,
                    ).copyWith(height: 1.0),
                  ),
                );
              }).toList();
            },

            items: districts.map<DropdownMenuItem<String>>((d) {
              final String idStr = ((d?.id) ?? '').toString();
              final String name = ((d?.districtName) ?? '').toString();

              return DropdownMenuItem<String>(
                value: idStr,
                child: Align(
                  alignment: fieldAlignment,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _dropdownTextStyle(
                      screenHeight,
                    ).copyWith(height: 1.0),
                  ),
                ),
              );
            }).toList(),

            onChanged: (String? value) {
              if (value == null) return;

              dynamic picked;
              for (final d in districts) {
                if (((d?.id) ?? '').toString() == value) {
                  picked = d;
                  break;
                }
              }

              signUpController.districtID.value = value;
              selectedDistrict = ((picked?.districtName) ?? '').toString();
            },
          ),
        );
      }),
    );
  }

  Widget _premiumUploadBox({
    required double height,
    required bool hasImage,
    required String imagePath,
    required String emptyText,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        color: const Color(0xff3269D2).withOpacity(.55),
        strokeWidth: 1.6,
        dashPattern: const [7, 4],
        borderType: BorderType.RRect,
        radius: const Radius.circular(16),
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xff061437).withOpacity(.72),
            borderRadius: BorderRadius.circular(16),
          ),
          child: hasImage
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(File(imagePath), fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onRemove,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.black.withOpacity(.62),
                          child: const Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/icons/upload_image.png", height: 28),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          emptyText,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.rubik(
                            color: const Color(0xffA0C3FF).withOpacity(.72),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

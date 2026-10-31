import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/widgets/auth_textfield.dart';
import 'package:watandaronline/widgets/default_button.dart';
import '../controllers/add_payment_controller.dart';
import 'package:easy_localization/easy_localization.dart';
import '../controllers/currency_controller_new.dart';
import '../controllers/payment_method_controller.dart';
import '../controllers/payment_type_controller.dart';
import '../controllers/sign_in_controller.dart';
import '../global controller/languages_controller.dart';
import '../models/currency_model.dart';
import '../models/payment_type_model.dart';
import '../utils/colors.dart';
import '../widgets/custom_text.dart';

class CreatePaymentsScreen extends StatefulWidget {
  CreatePaymentsScreen({super.key});

  @override
  State<CreatePaymentsScreen> createState() => _CreatePaymentsScreenState();
}

class _CreatePaymentsScreenState extends State<CreatePaymentsScreen> {
  SignInController signInController = Get.put(SignInController());

  CurrencyController currencyController = Get.put(CurrencyController());
  PaymentMethodController paymentMethodController = Get.put(
    PaymentMethodController(),
  );
  PaymentTypeController paymentTypeController = Get.put(
    PaymentTypeController(),
  );

  final box = GetStorage();

  List commissionpaidby = [];

  RxString person = "".obs;

  LanguagesController languagesController = Get.put(LanguagesController());

  AddPaymentController addPaymentController = Get.put(AddPaymentController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    paymentMethodController.fetchmethods();
    currencyController.fetchCurrency();
    paymentTypeController.fetchtypes();
    _resetPaymentMethod();

    commissionpaidby = [
      languagesController.tr("SENDER"),
      languagesController.tr("RECEIVER"),
    ];
  }

  var selectedMethod = "".obs;
  var selectedType = "".obs;
  var selectedcurrency = "".obs;

  void _resetPaymentMethod() {
    addPaymentController.payment_method_id.value = '';
    selectedMethod.value = '';

    addPaymentController.amountController.clear();
    addPaymentController.trackingCodeController.clear();
    addPaymentController.noteController.clear();
    addPaymentController.payment_type_id.value = '';
    selectedType.value = '';
    addPaymentController.paymentDate.value = '';
    addPaymentController.selectedDate.value = DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime.now());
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
          automaticallyImplyLeading: false,
          centerTitle: true,

          leading: IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xffF0B953),
              size: 20,
            ),
          ),

          title: Text(
            languagesController.tr("ADD_NEW_RECEIPT"),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: .3,
            ),
          ),
        ),
        resizeToAvoidBottomInset: false,
        body: Container(
          height: screenHeight,
          width: screenWidth,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: ListView(
              physics: BouncingScrollPhysics(),
              children: [
                KText(
                  text: languagesController.tr("PAYMENT_METHOD"),
                  color: Colors.grey.shade600,
                  fontSize: screenHeight * 0.020,
                ),
                SizedBox(height: 5),

                Obx(() {
                  final methods =
                      paymentMethodController
                          .allmethods
                          .value
                          .data
                          ?.paymentMethods ??
                      [];

                  return Container(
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
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: DropdownButtonFormField<String>(
                      dropdownColor: const Color(0xff04163E),
                      isExpanded: true,
                      alignment: box.read("language").toString() != "Fa"
                          ? Alignment.centerLeft
                          : Alignment.centerRight,

                      value:
                          addPaymentController.payment_method_id.value.isEmpty
                          ? null
                          : addPaymentController.payment_method_id.value,

                      items: methods.map((m) {
                        return DropdownMenuItem<String>(
                          value: m.id.toString(),
                          child: Text(
                            m.methodName?.toString() ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),

                      onChanged: (value) {
                        if (value == null) return;

                        addPaymentController.payment_method_id.value = value;

                        final selected = methods.firstWhere(
                          (m) => m.id.toString() == value,
                          orElse: () => methods.first,
                        );

                        selectedMethod.value =
                            selected.methodName?.toString() ?? '';
                      },

                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),

                      icon: Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xffF0B953).withOpacity(.15),
                          border: Border.all(
                            color: const Color(0xffF0B953).withOpacity(.25),
                          ),
                        ),
                        child: const Center(
                          child: FaIcon(
                            FontAwesomeIcons.chevronDown,
                            color: Color(0xffF0B953),
                            size: 13,
                          ),
                        ),
                      ),

                      hint: KText(
                        text: selectedMethod.value.isEmpty
                            ? ''
                            : selectedMethod.value,
                        fontSize: 15,
                        color: Colors.white.withOpacity(.55),
                      ),
                    ),
                  );
                }),

                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    KText(
                      text: languagesController.tr("AMOUNT"),
                      color: Colors.grey.shade600,
                      fontSize: screenHeight * 0.020,
                    ),
                    KText(
                      text: languagesController.tr("CURRENCY"),
                      color: Colors.grey.shade600,
                      fontSize: screenHeight * 0.020,
                    ),
                  ],
                ),
                SizedBox(height: 5),

                Container(
                  height: 58,
                  width: screenWidth,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Container(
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
                            child: TextField(
                              controller: addPaymentController.amountController,
                              keyboardType: TextInputType.phone,
                              textAlignVertical: TextAlignVertical.center,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}'),
                                ),
                              ],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                isDense: false,
                                hintText: languagesController.tr("AMOUNT"),
                                hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(.45),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              onChanged: (value) {},
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        flex: 2,
                        child: Obx(() {
                          final List<Currency> currencies =
                              (currencyController
                                          .allcurrency
                                          .value
                                          .data
                                          ?.currencies ??
                                      <dynamic>[])
                                  .cast<Currency>();

                          return Container(
                            height: 58,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: box.read("language").toString() == "Fa"
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: Colors.white.withOpacity(.04),
                              border: Border.all(
                                width: 1,
                                color: Colors.white.withOpacity(.08),
                              ),
                            ),
                            child: Text(
                              box.read("currency_code").toString(),
                              style: const TextStyle(
                                color: Color(0xffF0B953),
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 10),
                KText(
                  text: languagesController.tr("PAYMENT_DATE"),
                  color: Colors.grey.shade600,
                  fontSize: screenHeight * 0.020,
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Container(
                          height: 36,
                          width: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xffF0B953).withOpacity(.15),
                            border: Border.all(
                              color: const Color(0xffF0B953).withOpacity(.25),
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                              color: Color(0xffF0B953),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Obx(
                            () => KText(
                              text: addPaymentController.selectedDate.value,
                              fontSize: 15,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        GestureDetector(
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );

                            if (pickedDate != null) {
                              String formattedDate =
                                  "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";

                              addPaymentController.selectedDate.value =
                                  formattedDate;
                            }
                          },
                          child: Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xffF0B953).withOpacity(.15),
                              border: Border.all(
                                color: const Color(0xffF0B953).withOpacity(.25),
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.edit_calendar_rounded,
                                size: 18,
                                color: Color(0xffF0B953),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 10),
                KText(
                  text: languagesController.tr("TRACKING_CODE"),
                  color: Colors.grey.shade600,
                  fontSize: screenHeight * 0.020,
                ),
                SizedBox(height: 5),
                AuthTextField(
                  hintText: "",
                  controller: addPaymentController.trackingCodeController,
                  txtColor: Colors.white,
                ),

                SizedBox(height: 10),
                KText(
                  text: languagesController.tr("NOTES"),
                  color: Colors.grey.shade600,
                  fontSize: screenHeight * 0.020,
                ),
                SizedBox(height: 5),
                AuthTextField(
                  hintText: "",
                  controller: addPaymentController.noteController,
                  txtColor: Colors.white,
                ),
                SizedBox(height: 10),
                KText(
                  text: languagesController.tr("PAYMENT_TYPE"),
                  color: Colors.grey.shade600,
                  fontSize: screenHeight * 0.020,
                ),
                SizedBox(height: 5),

                Obx(() {
                  final List<PaymentType> types =
                      (paymentTypeController
                                  .alltypes
                                  .value
                                  .data
                                  ?.paymentTypes ??
                              <dynamic>[])
                          .cast<PaymentType>();

                  return Container(
                    height: 58,
                    width: screenWidth,
                    alignment: Alignment.center,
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
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      isDense: false,
                      itemHeight: 58,
                      dropdownColor: const Color(0xff04163E),

                      alignment: box.read("language").toString() != "Fa"
                          ? Alignment.centerLeft
                          : Alignment.centerRight,

                      value: addPaymentController.payment_type_id.value.isEmpty
                          ? null
                          : addPaymentController.payment_type_id.value,

                      items: types.map((t) {
                        final String idStr = (t.id ?? '').toString();
                        final String name = t.name?.toString() ?? '';

                        return DropdownMenuItem<String>(
                          value: idStr,
                          alignment: box.read("language").toString() != "Fa"
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),

                      selectedItemBuilder: (context) {
                        return types.map<Widget>((t) {
                          final String name = t.name?.toString() ?? '';

                          return Align(
                            alignment: box.read("language").toString() != "Fa"
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList();
                      },

                      onChanged: (value) {
                        if (value == null) return;

                        addPaymentController.payment_type_id.value = value;

                        String pickedName = '';

                        for (final t in types) {
                          final String idStr = (t.id ?? '').toString();

                          if (idStr == value) {
                            pickedName = t.name?.toString() ?? '';
                            break;
                          }
                        }

                        selectedType.value = pickedName;
                      },

                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),

                      icon: Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xffF0B953).withOpacity(.15),
                          border: Border.fromBorderSide(
                            BorderSide(
                              color: Color(0xffF0B953).withOpacity(.25),
                            ),
                          ),
                        ),
                        child: const Center(
                          child: FaIcon(
                            FontAwesomeIcons.chevronDown,
                            color: Color(0xffF0B953),
                            size: 13,
                          ),
                        ),
                      ),

                      hint: Align(
                        alignment: box.read("language").toString() != "Fa"
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        child: KText(
                          text: selectedType.value.isEmpty
                              ? ''
                              : selectedType.value,
                          fontSize: 15,
                          color: Colors.white.withOpacity(.55),
                        ),
                      ),
                    ),
                  );
                }),

                SizedBox(height: 10),
                KText(
                  text: languagesController.tr("UPLOAD_IMAGES"),
                  color: Colors.grey.shade600,
                  fontSize: screenHeight * 0.020,
                ),
                SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      buildImageUploaderBox(
                        context,
                        languagesController.tr("IMAGE_ONE"),
                        addPaymentController.paymentImagePath,
                        () => addPaymentController.pickImage("payment"),
                      ),

                      const SizedBox(width: 12),

                      buildImageUploaderBox(
                        context,
                        languagesController.tr("IMAGE_TWO"),
                        addPaymentController.extraImage1Path,
                        () => addPaymentController.pickImage("extra1"),
                      ),

                      const SizedBox(width: 12),

                      buildImageUploaderBox(
                        context,
                        languagesController.tr("IMAGE_THREE"),
                        addPaymentController.extraImage2Path,
                        () => addPaymentController.pickImage("extra2"),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),
                Obx(
                  () => DefaultButton(
                    buttonName: addPaymentController.isLoading.value == false
                        ? languagesController.tr("ADD_NOW")
                        : languagesController.tr("PLEASE_WAIT"),
                    onPressed: () {
                      if (addPaymentController.payment_method_id.value == '' ||
                          addPaymentController.amountController.text.isEmpty ||
                          addPaymentController.selectedDate.value ==
                              '' || // <-- FIXED
                          addPaymentController
                              .trackingCodeController
                              .text
                              .isEmpty ||
                          addPaymentController.noteController.text.isEmpty) {
                        Fluttertoast.showToast(
                          msg: languagesController.tr("FILL_DATA_CORRECTLY"),
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.BOTTOM,
                          timeInSecForIosWeb: 1,
                          backgroundColor: Colors.black,
                          textColor: Colors.white,
                          fontSize: 16.0,
                        );
                      } else {
                        addPaymentController.addNow();
                        print("all is ok..........");
                      }
                    },
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget buildImageUploaderBox(
  BuildContext context,
  String label,
  RxString imagePath,
  VoidCallback onPick,
) {
  return Obx(
    () => Stack(
      children: [
        GestureDetector(
          onTap: onPick,
          child: Container(
            width: 160,
            height: 150,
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
              child: imagePath.value.isNotEmpty
                  ? Image.file(
                      File(imagePath.value),
                      width: 160,
                      height: 150,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: const Color(0xff04163E),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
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

                              const SizedBox(height: 10),

                              KText(
                                text: label,
                                fontSize: 12,
                                color: Colors.white.withOpacity(.70),
                                fontWeight: FontWeight.w600,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),

        if (imagePath.value.isNotEmpty)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () {
                imagePath.value = '';
              },
              child: Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(.55),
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
    ),
  );
}

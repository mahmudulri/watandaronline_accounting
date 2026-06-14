import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/widgets/default_button.dart';

import '../controllers/change_password_controller.dart';
import '../global controller/languages_controller.dart';
import '../utils/colors.dart';
import '../widgets/custom_text.dart';

class ChangePasswordScreen extends StatefulWidget {
  ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final ChangePasswordController changePasswordController = Get.put(
    ChangePasswordController(),
  );

  LanguagesController languagesController = Get.put(LanguagesController());

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  final box = GetStorage();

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
          languagesController.tr("CHANGE_PASSWORD"),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),

      resizeToAvoidBottomInset: false,
      key: _scaffoldKey,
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
                  Obx(
                    () =>
                        _fieldTitle(languagesController.tr("CURRENT_PASSWORD")),
                  ),
                  const SizedBox(height: 8),
                  ChangePinBox(
                    hintText: languagesController.tr("CURRENT_PASSWORD"),
                    controller: changePasswordController.currentpassController,
                  ),

                  const SizedBox(height: 18),

                  Obx(
                    () => _fieldTitle(languagesController.tr("NEW_PASSWORD")),
                  ),
                  const SizedBox(height: 8),
                  ChangePinBox(
                    hintText: languagesController.tr("NEW_PASSWORD"),
                    controller: changePasswordController.newpassController,
                  ),

                  const SizedBox(height: 18),

                  Obx(
                    () => _fieldTitle(
                      languagesController.tr("CONFIRM_NEW_PASSWORD"),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ChangePinBox(
                    hintText: languagesController.tr("CONFIRM_NEW_PASSWORD"),
                    controller: changePasswordController.confirmpassController,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Obx(
              () => GestureDetector(
                onTap: changePasswordController.isLoading.value
                    ? null
                    : () {
                        if (changePasswordController
                                .currentpassController
                                .text
                                .isEmpty ||
                            changePasswordController
                                .newpassController
                                .text
                                .isEmpty ||
                            changePasswordController
                                .confirmpassController
                                .text
                                .isEmpty) {
                          Fluttertoast.showToast(
                            msg: languagesController.tr("FILL_DATA_CORRECTLY"),
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: Colors.red,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        } else {
                          changePasswordController.change();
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
                      changePasswordController.isLoading.value == false
                          ? languagesController.tr("CHANGE_NOW")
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

class ChangePinBox extends StatefulWidget {
  const ChangePinBox({super.key, this.hintText, this.controller});

  final String? hintText;
  final TextEditingController? controller;

  @override
  State<ChangePinBox> createState() => _ChangePinBoxState();
}

class _ChangePinBoxState extends State<ChangePinBox> {
  bool isObscure = true;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            child: TextField(
              controller: widget.controller,
              obscureText: isObscure,
              cursorColor: const Color(0xffF4C542),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(.42),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                isObscure = !isObscure;
              });
            },
            child: Icon(
              isObscure
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: Colors.white.withOpacity(.58),
              size: 21,
            ),
          ),
        ],
      ),
    );
  }
}

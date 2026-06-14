import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:watandaronline/controllers/change_pin_controller.dart';
import 'package:watandaronline/widgets/auth_textfield.dart';
import 'package:watandaronline/widgets/default_button.dart';

import '../global controller/languages_controller.dart';

class ChangePin extends StatelessWidget {
  ChangePin({super.key});
  final changePinController = Get.find<ChangePinController>();

  final languagesController = Get.find<LanguagesController>();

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
          languagesController.tr("CHANGE_PIN"),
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
        color: const Color(0xff02153A),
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
                  _fieldTitle(languagesController.tr("OLD_PIN")),
                  const SizedBox(height: 8),
                  _premiumTextField(
                    hintText: languagesController.tr("ENTER_YOUR_OLD_PIN"),
                    controller: changePinController.oldPinController,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 18),

                  _fieldTitle(languagesController.tr("NEW_PIN")),
                  const SizedBox(height: 8),
                  _premiumTextField(
                    hintText: languagesController.tr("ENTER_YOUR_NEW_PIN"),
                    controller: changePinController.newPinController,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Obx(
              () => GestureDetector(
                onTap: changePinController.isLoading.value
                    ? null
                    : () {
                        if (changePinController.oldPinController.text.isEmpty ||
                            changePinController.newPinController.text.isEmpty) {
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
                          changePinController.change();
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
                      changePinController.isLoading.value == false
                          ? languagesController.tr("CHANGE")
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
      cursorColor: const Color(0xffF4C542),
      obscureText: true,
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

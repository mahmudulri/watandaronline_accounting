import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:watandaronline/controllers/change_pin_controller.dart';
import 'package:watandaronline/global%20controller/languages_controller.dart';
import 'package:watandaronline/widgets/default_button.dart';
import '../controllers/sub_reseller_password_controller.dart';
import '../utils/colors.dart';

class ChangeSubPasswordScreen extends StatelessWidget {
  final String? subID;

  ChangeSubPasswordScreen({super.key, this.subID});

  final SubresellerPassController passwordController = Get.put(
    SubresellerPassController(),
  );
  final languagesController = Get.find<LanguagesController>();

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    var screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xff02153A),
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back, color: Colors.white),
        ),
        backgroundColor: const Color(0xff02153A),
        elevation: 0.0,
        centerTitle: true,
        title: Text(
          languagesController.tr("SET_PASSWORD"),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        color: const Color(0xff071B3B),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      _fieldTitle(languagesController.tr("NEW_PASSWORD")),
                      const SizedBox(height: 8),
                      PasswordBox(
                        controller: passwordController.newpassController,
                      ),

                      const SizedBox(height: 18),

                      _fieldTitle(languagesController.tr("CONFIRM_PASSWORD")),
                      const SizedBox(height: 8),
                      PasswordBox(
                        controller: passwordController.confirmpassController,
                      ),

                      const SizedBox(height: 18),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: const Color(0xffF4C542).withOpacity(.12),
                          border: Border.all(
                            color: const Color(0xffF4C542).withOpacity(.22),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xffF4C542),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                languagesController.tr(
                                  "PASSWORD_LENGTH_SHOULD_BE_MINIMUM_8_CHARACTER",
                                ),
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.72),
                                  fontSize: 12.5,
                                  height: 1.35,
                                  fontWeight: FontWeight.w600,
                                ),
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
                    onTap: passwordController.isLoading.value
                        ? null
                        : () {
                            final newPassword = passwordController
                                .newpassController
                                .text
                                .trim();
                            final confirmPassword = passwordController
                                .confirmpassController
                                .text
                                .trim();

                            if (newPassword.isEmpty ||
                                confirmPassword.isEmpty) {
                              Fluttertoast.showToast(
                                msg: languagesController.tr(
                                  "FILL_DATA_CORRECTLY",
                                ),
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: Colors.redAccent,
                                textColor: Colors.white,
                                fontSize: 16.0,
                              );
                              return;
                            }

                            if (newPassword.length < 8 ||
                                confirmPassword.length < 8) {
                              Fluttertoast.showToast(
                                msg: languagesController.tr(
                                  "MINIMUM_8_CHARACTERS_REQUIRED",
                                ),
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: Colors.redAccent,
                                textColor: Colors.white,
                                fontSize: 16.0,
                              );
                              return;
                            }

                            if (newPassword != confirmPassword) {
                              Fluttertoast.showToast(
                                msg: languagesController.tr(
                                  "PASSWORD_NOT_MATCH",
                                ),
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: Colors.redAccent,
                                textColor: Colors.white,
                                fontSize: 16.0,
                              );
                              return;
                            }

                            passwordController.change(subID);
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
                          passwordController.isLoading.value == false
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

class PasswordBox extends StatefulWidget {
  const PasswordBox({
    super.key,
    this.controller,
    this.minLength = 8,
    this.hintText,
  });

  final TextEditingController? controller;
  final int? minLength;
  final String? hintText;

  @override
  State<PasswordBox> createState() => _PasswordBoxState();
}

class _PasswordBoxState extends State<PasswordBox> {
  String? _errorText;
  bool isObscure = true;

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  @override
  Widget build(BuildContext context) {
    final bool hasError = _errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 54,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withOpacity(.07),
            border: Border.all(
              color: hasError
                  ? Colors.redAccent.withOpacity(.90)
                  : Colors.white.withOpacity(.10),
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xffF4C542).withOpacity(.14),
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: Color(0xffF4C542),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  maxLength: 50,
                  obscureText: isObscure,
                  cursorColor: const Color(0xffF4C542),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    counterText: "",
                    border: InputBorder.none,
                    hintText: widget.hintText,
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(.42),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      if (value.isEmpty) {
                        _errorText = languagesController.tr(
                          "PASSWORD_IS_REQUIRED",
                        );
                      } else if (value.length < widget.minLength!) {
                        _errorText = languagesController.tr(
                          "MINIMUM_8_CHARACTERS_REQUIRED",
                        );
                      } else {
                        _errorText = null;
                      }
                    });
                  },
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
        ),

        if (_errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Text(
              _errorText!,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

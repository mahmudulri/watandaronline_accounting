import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../controllers/confirm_pin_controller.dart';
import '../global controller/languages_controller.dart';
import '../routes/routes.dart';
import '../utils/colors.dart';

class ConfirmPinScreen extends StatefulWidget {
  const ConfirmPinScreen({super.key});

  @override
  State<ConfirmPinScreen> createState() => _ConfirmPinScreenState();
}

class _ConfirmPinScreenState extends State<ConfirmPinScreen> {
  final confirmPinController = Get.find<ConfirmPinController>();
  final languagesController = Get.find<LanguagesController>();

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> verifyPin() async {
    if (confirmPinController.isLoading.value) return;

    if (confirmPinController.pinController.text.isEmpty ||
        confirmPinController.pinController.text.length != 4) {
      Fluttertoast.showToast(
        msg: languagesController.tr("ENTER_YOUR_PIN"),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    await confirmPinController.verify();

    if (confirmPinController.loadsuccess.value == false) {
      Get.toNamed(resultscreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return WillPopScope(
      onWillPop: () async {
        confirmPinController.pinController.clear();
        return true;
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: const Color(0xff02153A),
          appBar: AppBar(
            backgroundColor: const Color(0xff02153A),
            elevation: 0,
            centerTitle: true,
            leading: GestureDetector(
              onTap: () {
                confirmPinController.pinController.clear();
                Navigator.pop(context);
              },
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            title: Text(
              languagesController.tr("CONFIRM_YOUR_PIN"),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 25),

                Container(
                  width: screenWidth,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 25,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xff0B2A66), Color(0xff04163E)],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(.08),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(.20),
                        blurRadius: 16,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 170,
                        child: Lottie.asset(
                          'assets/loties/pin.json',
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Obx(
                        () => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              confirmPinController.isLoading.value == false
                                  ? languagesController.tr("CONFIRM_YOUR_PIN")
                                  : languagesController.tr("PLEASE_WAIT"),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 10),
                            confirmPinController.isLoading.value == true
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 1.5,
                                    ),
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      Container(
                        height: 58,
                        width: 150,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withOpacity(.06),
                          border: Border.all(
                            color: Colors.white.withOpacity(.12),
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          focusNode: _focusNode,
                          controller: confirmPinController.pinController,
                          maxLength: 4,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            letterSpacing: 8,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: '••••',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(.30),
                              fontSize: 22,
                              letterSpacing: 8,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.only(
                              top: 14,
                              left: 8,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                confirmPinController.pinController.clear();
                              },
                              child: Container(
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  color: Colors.white.withOpacity(.06),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(.12),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    languagesController.tr("CANCEL"),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Obx(
                              () => GestureDetector(
                                onTap: verifyPin,
                                child: Container(
                                  height: 56,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient:
                                        confirmPinController.isLoading.value ==
                                            false
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xff1E5EFF),
                                              Color(0xff0A2F7A),
                                            ],
                                          )
                                        : null,
                                    color:
                                        confirmPinController.isLoading.value ==
                                            true
                                        ? Colors.grey.withOpacity(.45)
                                        : null,
                                    boxShadow:
                                        confirmPinController.isLoading.value ==
                                            false
                                        ? [
                                            BoxShadow(
                                              color: Colors.blue.withOpacity(
                                                .28,
                                              ),
                                              blurRadius: 10,
                                              spreadRadius: 1,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Center(
                                    child: Text(
                                      languagesController.tr("VERIFY"),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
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
                ),

                const Spacer(),

                Obx(
                  () => confirmPinController.isLoading.value == true
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 22),
                          child: CircularProgressIndicator(
                            color: AppColors.defaultColor,
                            strokeWidth: 2,
                          ),
                        )
                      : const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

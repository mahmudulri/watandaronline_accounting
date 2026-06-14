import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/widgets/default_button.dart';
import '../controllers/change_pin_controller.dart';
import '../global controller/languages_controller.dart';
import '../widgets/custom_text.dart';

class SetSubresellerPin extends StatefulWidget {
  SetSubresellerPin({super.key, this.subID});

  String? subID;

  @override
  State<SetSubresellerPin> createState() => _SetSubresellerPinState();
}

class _SetSubresellerPinState extends State<SetSubresellerPin> {
  final ChangePinController setpinController = Get.put(ChangePinController());

  LanguagesController languagesController = Get.put(LanguagesController());

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    // ignore: deprecated_member_use
    return Scaffold(
      backgroundColor: const Color(0xff02153A),
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(Icons.arrow_back, color: Colors.white),
        ),
        backgroundColor: const Color(0xff02153A),
        elevation: 0.0,
        centerTitle: true,
        title: Text(
          languagesController.tr("SET_PIN"),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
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
                  Obx(() => _fieldTitle(languagesController.tr("NEW_PIN"))),
                  const SizedBox(height: 8),
                  Pinbox(
                    controller: setpinController.newPinController,
                    length: 4,
                  ),

                  const SizedBox(height: 18),

                  _fieldTitle(languagesController.tr("CONFIRM_PIN")),
                  const SizedBox(height: 8),
                  Pinbox(
                    controller: setpinController.confirmPinController,
                    length: 4,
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
                              "PIN_LENGTH_SHOULD_BE_4_CHARACTER",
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
                onTap: setpinController.isLoading.value
                    ? null
                    : () {
                        final newPin = setpinController.newPinController.text
                            .trim();
                        final confirmPin = setpinController
                            .confirmPinController
                            .text
                            .trim();

                        if (newPin.isEmpty || confirmPin.isEmpty) {
                          Fluttertoast.showToast(
                            msg: languagesController.tr("FILL_DATA_CORRECTLY"),
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: Colors.red,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        } else if (newPin != confirmPin) {
                          Fluttertoast.showToast(
                            msg: languagesController.tr("DONT_MATCH_BOTH_PIN"),
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: Colors.red,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        } else {
                          setpinController.setpin(widget.subID.toString());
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
                      setpinController.isLoading.value == false
                          ? languagesController.tr("CONFIRMATION")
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

class Pinbox extends StatefulWidget {
  const Pinbox({super.key, this.hintText, this.controller, this.length});

  final String? hintText;
  final int? length;
  final TextEditingController? controller;

  @override
  State<Pinbox> createState() => _PinboxState();
}

class _PinboxState extends State<Pinbox> {
  bool isObscure = true;
  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      width: double.infinity,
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
              color: const Color(0xffF4C542).withOpacity(.14),
            ),
            child: const Icon(
              Icons.pin_rounded,
              color: Color(0xffF4C542),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              maxLength: widget.length,
              controller: widget.controller,
              obscureText: isObscure,
              keyboardType: TextInputType.number,
              cursorColor: const Color(0xffF4C542),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                letterSpacing: 3,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                counterText: "",
                hintText: widget.hintText,
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(.42),
                  fontSize: 14,
                  letterSpacing: 0,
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

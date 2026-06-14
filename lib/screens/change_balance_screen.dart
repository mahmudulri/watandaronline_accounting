import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/controllers/change_balance_controller.dart';
import 'package:watandaronline/utils/colors.dart';
import 'package:watandaronline/widgets/auth_textfield.dart';
import 'package:watandaronline/widgets/default_button.dart';

import '../global controller/languages_controller.dart';

class ChangeBalanceScreen extends StatefulWidget {
  String? subID;
  ChangeBalanceScreen({super.key, this.subID});

  @override
  State<ChangeBalanceScreen> createState() => _ChangeBalanceScreenState();
}

class _ChangeBalanceScreenState extends State<ChangeBalanceScreen> {
  final BalanceController balanceController = Get.put(BalanceController());

  final languagesController = Get.find<LanguagesController>();

  bool isCreditSelected = false;
  bool isDebitSelected = false;
  final box = GetStorage();
  @override
  Widget build(BuildContext context) {
    print(widget.subID.toString());
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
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
          languagesController.tr("CHANGE_BALANCE"),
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
                  _fieldTitle(languagesController.tr("AMOUNT")),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _amountInputBox(
                          controller: balanceController.amountController,
                          hintText: languagesController.tr("ENTER_AMOUNT"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: _currencyBox(
                          currency: box.read("currency_code").toString(),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  _fieldTitle(languagesController.tr("SELECT_TYPE")),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: _typeButton(
                          title: languagesController.tr("CREDIT"),
                          icon: Icons.add_rounded,
                          selected: isCreditSelected,
                          onTap: () {
                            balanceController.status.value = "credit";
                            setState(() {
                              isCreditSelected = true;
                              isDebitSelected = false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _typeButton(
                          title: languagesController.tr("DEBIT"),
                          icon: Icons.remove_rounded,
                          selected: isDebitSelected,
                          onTap: () {
                            balanceController.status.value = "debit";
                            setState(() {
                              isCreditSelected = false;
                              isDebitSelected = true;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Obx(
              () => GestureDetector(
                onTap: balanceController.isLoading.value
                    ? null
                    : () {
                        if (balanceController.amountController.text.isEmpty ||
                            balanceController.status.value == '') {
                          Fluttertoast.showToast(
                            msg: languagesController.tr(
                              "ENTER_AMOUNT_OR_SELECT_TYPE",
                            ),
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: Colors.red,
                            textColor: Colors.white,
                            fontSize: 16.0,
                          );
                        } else {
                          if (balanceController.status.value == "credit") {
                            balanceController.credit(widget.subID.toString());
                          } else {
                            balanceController.debit(widget.subID.toString());
                          }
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
                      balanceController.isLoading.value == false
                          ? languagesController.tr("CONFIRM_NOW")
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

Widget _amountInputBox({
  required TextEditingController controller,
  required String hintText,
}) {
  return Container(
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: Colors.white.withOpacity(.07),
      border: Border.all(color: Colors.white.withOpacity(.10)),
    ),
    child: TextField(
      keyboardType: TextInputType.phone,
      controller: controller,
      cursorColor: const Color(0xffF4C542),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w700,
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

Widget _currencyBox({required String currency}) {
  return Container(
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: Colors.white.withOpacity(.07),
      border: Border.all(color: Colors.white.withOpacity(.10)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xffF4C542).withOpacity(.14),
          ),
          child: const Icon(
            Icons.payments_rounded,
            color: Color(0xffF4C542),
            size: 17,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            currency,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _typeButton({
  required String title,
  required IconData icon,
  required bool selected,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: selected
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xffF4C542), Color(0xffD4A017)],
              )
            : null,
        color: selected ? null : Colors.white.withOpacity(.07),
        border: Border.all(
          color: selected
              ? const Color(0xffF4C542).withOpacity(.28)
              : Colors.white.withOpacity(.10),
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: const Color(0xffF4C542).withOpacity(.22),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: selected ? const Color(0xff071B3B) : Colors.white,
            size: 20,
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              color: selected ? const Color(0xff071B3B) : Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ),
  );
}

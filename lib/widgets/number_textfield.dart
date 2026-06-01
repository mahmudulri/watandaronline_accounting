import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:watandaronline/controllers/bundles_controller.dart';
import 'package:watandaronline/controllers/service_controller.dart';
import 'package:watandaronline/helpers/language_helper.dart';

import '../global controller/languages_controller.dart';

class PasteRestrictionFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Check if new value comes from pasting
    if (newValue.text.length > oldValue.text.length) {
      // Try parsing the new value to an integer
      if (int.tryParse(newValue.text) == null) {
        // If it's not an integer, return the old value (block paste)
        Get.snackbar(
          "Error",
          "Only allow english number format",
          colorText: Colors.white,
          duration: Duration(milliseconds: 1000),
          backgroundColor: Colors.black,
        );
        return oldValue;
      }
    }

    return newValue;
  }
}

class CustomTextField extends StatefulWidget {
  final TextEditingController confirmPinController;

  final String languageData;

  CustomTextField({
    required this.confirmPinController,
    required this.languageData,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  final box = GetStorage();

  final ServiceController serviceController = Get.put(ServiceController());
  final BundleController bundleController = Get.put(BundleController());

  final languagesController = Get.find<LanguagesController>();

  String? errorMessage;
  void validateInput(String input) {
    // If reserveDigit list is empty
    if (serviceController.reserveDigit.isEmpty) {
      setState(() {
        box.write("permission", "yes"); // Automatically grant permission
        errorMessage = null; // Clear any error message
      });
      return; // Exit early since no further validation is needed
    }

    // If reserveDigit is not empty, apply all validation logic
    if (input.isEmpty) {
      setState(() {
        box.write("company_id", "");
        box.write("permission", "no");
        errorMessage = null;
      });
      bundleController.finalList.clear();
      bundleController.initialpage = 1;
      bundleController.fetchallbundles();
      print("Input is empty. Cleared company_id and fetched all bundles.");
      return; // Exit early
    }

    // Validate input against reserveDigit list
    bool isValid = serviceController.reserveDigit.any(
      (digit) => input.startsWith(digit),
    );

    if (!isValid) {
      setState(() {
        errorMessage =
            languagesController.tr("PLEASE_ENTER_A_CORRECT_NUMBER") +
            " ${box.read("maxlength")} " +
            languagesController.tr("DIGIT") +
            " " +
            languagesController.tr("NUMBER");

        box.write("permission", "no");
      });
    } else {
      setState(() {
        box.write("permission", "yes");
        errorMessage = null; // Clear error when valid
      });
    }

    // Proceed when the input length is 3, 4, or 10
    if (input.length == 3 || input.length == 4 || input.length == 10) {
      final services =
          serviceController.allserviceslist.value.data?.services ?? [];
      bool matchFound = false;

      for (var service in services) {
        for (var code in service.company?.companycodes ?? []) {
          print("Checking reservedDigit: ${code.reservedDigit}");

          // Check if the input starts with the reservedDigit
          if (input.startsWith(code.reservedDigit ?? '')) {
            // Set the matched company_id
            box.write("company_id", service.companyId);
            bundleController.initialpage = 1;

            // Clear and fetch bundles
            bundleController.finalList.clear();

            serviceController.fetchservices();
            bundleController.fetchallbundles();

            print(
              "Matched company_id: ${service.companyId} with input: $input",
            );
            matchFound = true;
            break;
          }
        }
        if (matchFound) break;
      }

      // If no match is found, clear the list and fetch all bundles
      if (!matchFound) {
        bundleController.finalList.clear();
        bundleController.initialpage = 1;
        bundleController.fetchallbundles();

        print(
          "No match found for input: $input. Cleared the finalList and fetched all bundles.",
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Container(
          height: 58,
          width: screenWidth,

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),

            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,

              colors: [Color(0xff0B2A66), Color(0xff04163E)],
            ),

            border: Border.all(color: Colors.white.withOpacity(.08), width: 1),

            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(.20),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, 5),
              ),
            ],
          ),

          child: TextField(
            maxLength: int.parse(box.read("maxlength")),

            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),

            controller: widget.confirmPinController,

            keyboardType: TextInputType.phone,

            inputFormatters: [
              PasteRestrictionFormatter(),
              FilteringTextInputFormatter.digitsOnly,
            ],

            decoration: InputDecoration(
              counterText: "",

              border: InputBorder.none,

              contentPadding: const EdgeInsets.symmetric(vertical: 17),

              hintText: widget.languageData,

              hintStyle: TextStyle(
                color: Colors.white54,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),

              /// SEARCH ICON
              prefixIcon: Container(
                margin: const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(.08),
                ),

                child: const Icon(
                  Icons.phone_android_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
              ),

              /// RIGHT BUTTON
              suffixIcon: Container(
                margin: const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),

                  gradient: const LinearGradient(
                    colors: [Color(0xff1E5EFF), Color(0xff0A2F7A)],
                  ),
                ),

                child: const Icon(Icons.numbers, color: Colors.white, size: 20),
              ),
            ),

            onChanged: (value) {
              validateInput(value);
            },
          ),
        ),

        /// ERROR MESSAGE
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(left: 14, top: 8),

            child: Text(
              errorMessage!,

              style: TextStyle(
                color: Colors.red.shade300,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}

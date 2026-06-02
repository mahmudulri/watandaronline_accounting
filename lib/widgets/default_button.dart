import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:watandaronline/utils/colors.dart';

// class DefaultButton extends StatelessWidget {
//   String? buttonName;
//   final VoidCallback? onPressed;
//   DefaultButton({super.key, this.buttonName, this.onPressed});

//   @override
//   Widget build(BuildContext context) {
//     var screenHeight = MediaQuery.of(context).size.height;
//     var screenWidth = MediaQuery.of(context).size.width;
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         height: 45,
//         width: screenWidth,
//         decoration: BoxDecoration(
//           color: AppColors.defaultColor,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Center(
//           child: Text(
//             buttonName.toString(),
//             style: TextStyle(
//               color: Color(0xffFFFFFF),
//               fontSize: 20,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class DefaultButton extends StatelessWidget {
  final String? buttonName;
  final VoidCallback? onPressed;

  const DefaultButton({super.key, this.buttonName, this.onPressed});

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 55,
        width: screenWidth,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xffF0B953),
          boxShadow: [
            BoxShadow(
              color: const Color(0xffF0B953).withOpacity(.25),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: Text(
            buttonName ?? "",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xff010E2A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: .3,
            ),
          ),
        ),
      ),
    );
  }
}

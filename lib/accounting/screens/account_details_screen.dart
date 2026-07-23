import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../global controller/languages_controller.dart';
import '../controllers/transactions_of_account_controller.dart';

class AccountDetailsScreen extends StatefulWidget {
  AccountDetailsScreen({super.key, this.accountID});

  final String? accountID;

  @override
  State<AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  final LanguagesController languageController =
      Get.find<LanguagesController>();

  final TransactionsOfAccountController transactionlistController = Get.put(
    TransactionsOfAccountController(),
  );

  @override
  void initState() {
    super.initState();
    transactionlistController.fetchdata(widget.accountID.toString());
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          languageController.tr("ACCOUNT_DETAILS"),
          style: GoogleFonts.rubik(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.white,
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        height: screenHeight,
        width: screenWidth,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFC5E3FF)],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/help_controller.dart';
import '../global controller/languages_controller.dart';

class Helpscreen extends StatefulWidget {
  Helpscreen({super.key});

  @override
  State<Helpscreen> createState() => _HelpscreenState();
}

class _HelpscreenState extends State<Helpscreen> {
  final helpController = Get.find<HelpController>();

  final languagesController = Get.find<LanguagesController>();

  String helpdata =
      "It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout. The point of using Lorem Ipsum is that it has a more-or-less normal distribution of letters, as opposed to using 'Content here, content here', making it look";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    helpController.helpService();
  }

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
          languagesController.tr("HELP"),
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Obx(
            () => helpController.isLoading.value == false
                ? ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount:
                        helpController.helpdata.value.data?.articles?.length ??
                        0,
                    itemBuilder: (context, index) {
                      final data =
                          helpController.helpdata.value.data!.articles![index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xff112B5A), Color(0xff071B3B)],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(.09),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.18),
                              blurRadius: 12,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: -22,
                              right: -22,
                              child: Container(
                                height: 90,
                                width: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(.035),
                                ),
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 44,
                                        width: 44,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(
                                            0xffF4C542,
                                          ).withOpacity(.14),
                                          border: Border.all(
                                            color: const Color(
                                              0xffF4C542,
                                            ).withOpacity(.22),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.help_outline_rounded,
                                          color: Color(0xffF4C542),
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          data.title.toString(),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            height: 1.25,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 14),

                                  Container(
                                    height: 1,
                                    width: double.infinity,
                                    color: Colors.white.withOpacity(.10),
                                  ),

                                  const SizedBox(height: 14),

                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 34,
                                        width: 34,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(
                                            0xff0A84FF,
                                          ).withOpacity(.16),
                                        ),
                                        child: const Icon(
                                          Icons.question_answer_outlined,
                                          color: Color(0xff8BC7FF),
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          data.description.toString(),
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              .72,
                                            ),
                                            fontSize: 13.5,
                                            height: 1.45,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : const Center(
                    child: CircularProgressIndicator(color: Color(0xffF4C542)),
                  ),
          ),
        ),
      ),
    );
  }
}

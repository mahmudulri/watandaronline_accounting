//-------------------------------Accounting icon & notification icon-------------//
  
  // GestureDetector(
  //               onTap: () {
  //                 Get.to(() => AccountingBaseScreen());
  //               },

  //               child: Image.asset("assets/icons/bank.png", height: 24),
  //             ),
  //             SizedBox(width: 10),

  //             Obx(
  //               () => notificationController.isLoading.value == false
  //                   ? GestureDetector(
  //                       onTap: () {
  //                         showGeneralDialog(
  //                           context: context,
  //                           barrierDismissible: true,
  //                           barrierLabel: "Notification",
  //                           barrierColor: Colors.black54,
  //                           transitionDuration: const Duration(
  //                             milliseconds: 300,
  //                           ),
  //                           pageBuilder: (context, animation, secondaryAnimation) {
  //                             final isRTL = box.read("direction") == "rtl";

  //                             return GestureDetector(
  //                               onTap: () => Navigator.of(context).pop(),
  //                               child: Material(
  //                                 color: Colors.transparent,
  //                                 child: Align(
  //                                   alignment: Alignment.topCenter,
  //                                   child: Padding(
  //                                     padding: const EdgeInsets.all(8.0),
  //                                     child: Column(
  //                                       crossAxisAlignment: isRTL
  //                                           ? CrossAxisAlignment.end
  //                                           : CrossAxisAlignment.start,
  //                                       children: [
  //                                         // 🔺 TRIANGLE
  //                                         Padding(
  //                                           padding: const EdgeInsets.only(
  //                                             top: 70,
  //                                           ),
  //                                           child: Row(
  //                                             mainAxisAlignment: isRTL
  //                                                 ? MainAxisAlignment.end
  //                                                 : MainAxisAlignment.start,
  //                                             children: [
  //                                               SizedBox(width: isRTL ? 0 : 55),
  //                                               // CustomPaint(
  //                                               //   size: const Size(20, 10),
  //                                               //   painter: TrianglePainter(),
  //                                               // ),
  //                                               SizedBox(
  //                                                 width: isRTL ? 300 : 0,
  //                                               ),
  //                                             ],
  //                                           ),
  //                                         ),

  //                                         Container(
  //                                           height: 450,
  //                                           width: screenWidth,
  //                                           decoration: BoxDecoration(
  //                                             color: Colors.white,
  //                                             borderRadius:
  //                                                 BorderRadius.circular(12),
  //                                             boxShadow: [
  //                                               BoxShadow(
  //                                                 color: Colors.black
  //                                                     .withOpacity(0.15),
  //                                                 blurRadius: 20,
  //                                                 offset: Offset(0, 10),
  //                                               ),
  //                                             ],
  //                                           ),
  //                                           child: Column(
  //                                             children: [
  //                                               Expanded(
  //                                                 child:
  //                                                     notificationController
  //                                                             .allnotificationlist
  //                                                             .value
  //                                                             .data
  //                                                             ?.notifications
  //                                                             ?.isEmpty ??
  //                                                         true
  //                                                     ? Center(
  //                                                         child: Column(
  //                                                           mainAxisAlignment:
  //                                                               MainAxisAlignment
  //                                                                   .center,
  //                                                           children: [
  //                                                             Icon(
  //                                                               Icons
  //                                                                   .notifications_none,
  //                                                               size: 64,
  //                                                               color: Colors
  //                                                                   .grey[400],
  //                                                             ),
  //                                                             SizedBox(
  //                                                               height: 16,
  //                                                             ),
  //                                                             Text(
  //                                                               'No notifications',
  //                                                               style: TextStyle(
  //                                                                 color: Colors
  //                                                                     .grey[600],
  //                                                                 fontSize: 16,
  //                                                               ),
  //                                                             ),
  //                                                           ],
  //                                                         ),
  //                                                       )
  //                                                     : ListView.separated(
  //                                                         padding:
  //                                                             EdgeInsets.all(
  //                                                               18,
  //                                                             ),
  //                                                         itemCount:
  //                                                             notificationController
  //                                                                 .allnotificationlist
  //                                                                 .value
  //                                                                 .data!
  //                                                                 .notifications!
  //                                                                 .length,
  //                                                         separatorBuilder:
  //                                                             (context, index) {
  //                                                               return SizedBox(
  //                                                                 height: 4,
  //                                                               );
  //                                                             },
  //                                                         itemBuilder: (context, index) {
  //                                                           final data =
  //                                                               notificationController
  //                                                                   .allnotificationlist
  //                                                                   .value
  //                                                                   .data!
  //                                                                   .notifications![index];
  //                                                           final isRead =
  //                                                               data.isRead ??
  //                                                               false;

  //                                                           return Container(
  //                                                             decoration: BoxDecoration(
  //                                                               color: isRead
  //                                                                   ? Colors
  //                                                                         .white
  //                                                                   : Colors
  //                                                                         .blue[50],
  //                                                               borderRadius:
  //                                                                   BorderRadius.circular(
  //                                                                     8,
  //                                                                   ),
  //                                                             ),
  //                                                             child: ListTile(
  //                                                               contentPadding:
  //                                                                   EdgeInsets.symmetric(
  //                                                                     horizontal:
  //                                                                         12,
  //                                                                     vertical:
  //                                                                         8,
  //                                                                   ),
  //                                                               leading: Container(
  //                                                                 width: 48,
  //                                                                 height: 48,
  //                                                                 decoration: BoxDecoration(
  //                                                                   color:
  //                                                                       isRead
  //                                                                       ? Colors
  //                                                                             .grey[300]
  //                                                                       : Colors
  //                                                                             .blue[100],
  //                                                                   shape: BoxShape
  //                                                                       .circle,
  //                                                                 ),
  //                                                                 child: Icon(
  //                                                                   Icons
  //                                                                       .notifications,
  //                                                                   color:
  //                                                                       isRead
  //                                                                       ? Colors
  //                                                                             .grey[600]
  //                                                                       : Colors
  //                                                                             .blue[700],
  //                                                                   size: 24,
  //                                                                 ),
  //                                                               ),
  //                                                               title: Row(
  //                                                                 children: [
  //                                                                   Expanded(
  //                                                                     child: Text(
  //                                                                       data.title?.toString() ??
  //                                                                           'No title',
  //                                                                       style: TextStyle(
  //                                                                         fontWeight:
  //                                                                             isRead
  //                                                                             ? FontWeight.normal
  //                                                                             : FontWeight.bold,
  //                                                                         fontSize:
  //                                                                             16,
  //                                                                         color:
  //                                                                             Colors.black87,
  //                                                                       ),
  //                                                                     ),
  //                                                                   ),
  //                                                                   if (!isRead)
  //                                                                     Container(
  //                                                                       width:
  //                                                                           8,
  //                                                                       height:
  //                                                                           8,
  //                                                                       decoration: BoxDecoration(
  //                                                                         color:
  //                                                                             Colors.blue,
  //                                                                         shape:
  //                                                                             BoxShape.circle,
  //                                                                       ),
  //                                                                     ),
  //                                                                 ],
  //                                                               ),
  //                                                               subtitle: Column(
  //                                                                 crossAxisAlignment:
  //                                                                     CrossAxisAlignment
  //                                                                         .start,
  //                                                                 children: [
  //                                                                   SizedBox(
  //                                                                     height: 4,
  //                                                                   ),
  //                                                                   Text(
  //                                                                     data.message
  //                                                                             ?.toString() ??
  //                                                                         'No message',
  //                                                                     style: TextStyle(
  //                                                                       fontSize:
  //                                                                           14,
  //                                                                       color: Colors
  //                                                                           .grey[700],
  //                                                                     ),
  //                                                                     maxLines:
  //                                                                         2,
  //                                                                     overflow:
  //                                                                         TextOverflow
  //                                                                             .ellipsis,
  //                                                                   ),
  //                                                                   SizedBox(
  //                                                                     height: 4,
  //                                                                   ),
  //                                                                   Text(
  //                                                                     isRead
  //                                                                         ? 'Read'
  //                                                                         : 'Unread',
  //                                                                     style: TextStyle(
  //                                                                       fontSize:
  //                                                                           12,
  //                                                                       color:
  //                                                                           isRead
  //                                                                           ? Colors.grey[500]
  //                                                                           : Colors.blue[700],
  //                                                                       fontWeight:
  //                                                                           isRead
  //                                                                           ? FontWeight.normal
  //                                                                           : FontWeight.w500,
  //                                                                     ),
  //                                                                   ),
  //                                                                 ],
  //                                                               ),
  //                                                               onTap: () {
  //                                                                 // mypagecontroller.changePage(
  //                                                                 //   NotificationScreen(
  //                                                                 //     notificationID: data.id,
  //                                                                 //     title: data.title,
  //                                                                 //     message: data.message,
  //                                                                 //     status: data.isRead,
  //                                                                 //   ),
  //                                                                 //   isMainPage: false,
  //                                                                 // );
  //                                                                 Navigator.pop(
  //                                                                   context,
  //                                                                 );
  //                                                               },
  //                                                             ),
  //                                                           );
  //                                                         },
  //                                                       ),
  //                                               ),

  //                                               // if (!(notificationController.allnotificationlist.value.data?.notifications?.isEmpty ??
  //                                               //     true))
  //                                               //   Container(
  //                                               //     padding: EdgeInsets.all(
  //                                               //       10,
  //                                               //     ),
  //                                               //     decoration: BoxDecoration(
  //                                               //       border: Border(
  //                                               //         top: BorderSide(
  //                                               //           color: Colors.grey[200]!,
  //                                               //           width: 1,
  //                                               //         ),
  //                                               //       ),
  //                                               //     ),
  //                                               //     child: SizedBox(
  //                                               //       width: double.infinity,
  //                                               //       child: Row(
  //                                               //         mainAxisAlignment: MainAxisAlignment.end,
  //                                               //         children: [
  //                                               //           KText(
  //                                               //             text: languagesController.tr(
  //                                               //               "VIEW_ALL",
  //                                               //             ),

  //                                               //             fontSize: 14,
  //                                               //             fontWeight: FontWeight.w600,
  //                                               //             color: Colors.grey,
  //                                               //           ),
  //                                               //         ],
  //                                               //       ),
  //                                               //     ),
  //                                               //   ),
  //                                             ],
  //                                           ),
  //                                         ),
  //                                       ],
  //                                     ),
  //                                   ),
  //                                 ),
  //                               ),
  //                             );
  //                           },
  //                         );
  //                       },
  //                       child: badges.Badge(
  //                         badgeStyle: BadgeStyle(badgeColor: Colors.red),
  //                         badgeContent: KText(
  //                           text: notificationController.unreadlength
  //                               .toString(),
  //                           fontSize: 8,
  //                           color: Colors.white,
  //                         ),
  //                         child: Icon(
  //                           Icons.notifications,
  //                           color: AppColors.defaultColor,
  //                           size: MediaQuery.of(context).size.height * 0.032,
  //                         ),
  //                       ),
  //                     )
  //                   : badges.Badge(
  //                       badgeContent: KText(
  //                         text: "",
  //                         fontSize: 12,
  //                         color: Colors.white,
  //                       ),
  //                       child: Icon(
  //                         Icons.notifications,
  //                         color: AppColors.defaultColor,
  //                         size: MediaQuery.of(context).size.height * 0.030,
  //                       ),
  //                     ),
  //             ),
  //             SizedBox(width: 10),
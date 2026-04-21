import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:legal_mobile/helper/colors.dart';

class ErrorMessage {
  static void show(BuildContext context, String message, {Duration? duration}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final overlay = Navigator.of(context).overlay;
      if (overlay == null) {
        print("Overlay is null");
        return;
      }

      late OverlayEntry overlayEntry;
      double currentTime = 1;
      double durationInSeconds = (duration ?? Duration(seconds: 5)).inSeconds
          .toDouble();
      Timer? timer;
      bool overlayRemoved = false;

      overlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          top: 25,
          left: 0,
          right: 0,
          child: GestureDetector(
            onTap: () {
              if (!overlayRemoved) {
                _removeOverlayIfNeeded(overlayEntry);
                timer?.cancel();
                overlayRemoved = true;
              }
            },
            onVerticalDragUpdate: (_) {
              if (!overlayRemoved) {
                _removeOverlayIfNeeded(overlayEntry);
                timer?.cancel();
                overlayRemoved = true;
              }
            },
            onHorizontalDragUpdate: (_) {
              if (!overlayRemoved) {
                _removeOverlayIfNeeded(overlayEntry);
                timer?.cancel();
                overlayRemoved = true;
              }
            },
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.start, // Align children to the start
                    crossAxisAlignment:
                        CrossAxisAlignment.start, // Align children to the top
                    children: [
                      // Column to allow Text to wrap to the next line if necessary
                      Expanded(
                        child: Row(
                          // Use a Row instead of Column to avoid wrapping unnecessary space
                          children: [
                            // SvgPicture.asset(
                            //   // Assets.Icon_error,
                            //   width: 20, // Fixed size for the icon
                            //   height: 20, // Adjust based on your needs
                            // ),
                            SizedBox(width: 8),
                            // Use an Expanded widget here to wrap the Text
                            Expanded(
                              // Expanded allows the text to use available space and wraps text properly
                              child: Text(
                                message,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow
                                    .ellipsis, // This will display .. when the text overflows
                                maxLines: 2, // Restrict the text to 2 lines
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8),
                      // CircularProgressIndicator stays in its place
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value:
                                  currentTime /
                                  durationInSeconds, // Progress based on time
                              strokeWidth: 3,
                              color: Colors.white,
                              backgroundColor: Colors.white.withOpacity(0.3),
                            ),
                            Text(
                              currentTime.toStringAsFixed(
                                0,
                              ), // Display currentTime
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      overlay.insert(overlayEntry);

      timer = Timer.periodic(Duration(milliseconds: 100), (timer) {
        if (currentTime < durationInSeconds) {
          currentTime +=
              0.1; // Increase by 0.1 every 100 milliseconds for smoother progress
        }

        overlayEntry.markNeedsBuild();

        if (currentTime >= durationInSeconds) {
          timer.cancel(); // Stop the timer when it reaches the duration
          if (!overlayRemoved) {
            _removeOverlayIfNeeded(overlayEntry); // Remove the overlay
            overlayRemoved = true;
          }
        }
      });
    });
  }

  static void _removeOverlayIfNeeded(OverlayEntry overlayEntry) {
    if (overlayEntry.mounted) {
      overlayEntry.remove();
    }
  }
}

class SuccessMessage {
  static void show(BuildContext context, String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final overlay = Navigator.of(context).overlay;
      if (overlay == null) {
        print("Overlay is null");
        return;
      }

      late OverlayEntry overlayEntry;
      double currentTime = 1;
      double durationInSeconds = 5;
      Timer? timer;
      bool overlayRemoved = false;

      overlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          top: 25,
          left: 0,
          right:
              0, // End at the right edge, making it stretch across the screen
          child: GestureDetector(
            onVerticalDragUpdate: (_) {
              // Remove the overlay when vertical scroll is detected
              if (!overlayRemoved) {
                _removeOverlayIfNeeded(overlayEntry);
                timer?.cancel();
                overlayRemoved = true;
              }
            },
            onHorizontalDragUpdate: (_) {
              if (!overlayRemoved) {
                _removeOverlayIfNeeded(overlayEntry);
                timer?.cancel();
                overlayRemoved = true;
              }
            },
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.successDialogColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          // SvgPicture.asset(Assets.Icon_check, height: 20, width: 20),
                          SizedBox(width: 8),
                          Text(
                            message,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 8),
                      // Circular progress and timer
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value:
                                  currentTime /
                                  durationInSeconds, // Progress based on time
                              strokeWidth: 3,
                              color: Colors.white,
                              backgroundColor: Colors.white.withOpacity(0.3),
                            ),
                            Text(
                              currentTime.toStringAsFixed(
                                0,
                              ), // Display currentTime
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      overlay.insert(overlayEntry);

      timer = Timer.periodic(Duration(milliseconds: 100), (timer) {
        if (currentTime < durationInSeconds) {
          currentTime +=
              0.1; // Increase by 0.1 every 100 milliseconds for smoother progress
        }

        overlayEntry.markNeedsBuild();

        if (currentTime >= durationInSeconds) {
          timer.cancel(); // Stop the timer when it reaches the duration
          if (!overlayRemoved) {
            _removeOverlayIfNeeded(overlayEntry); // Remove the overlay
            overlayRemoved = true;
          }
        }
      });
    });
  }

  static void _removeOverlayIfNeeded(OverlayEntry overlayEntry) {
    if (overlayEntry.mounted) {
      overlayEntry.remove();
    }
  }
}

String formatNumber(int number) {
  final formatter = NumberFormat('#,##0', 'en_US');
  return formatter.format(number).replaceAll(',', ' ');
}

class AutoDismissMessage {
  static void showSnackBar(BuildContext context, String message) {
    final snackBar = SnackBar(
      content: Text(message),
      duration: Duration(seconds: 5), // 5 soniyadan keyin o'chadi
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showDialogMessage(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false, // foydalanuvchi tashqariga bosib yopolmaydi
      builder: (context) {
        Future.delayed(Duration(seconds: 5), () {
          Navigator.of(context).pop(); // 5 soniyadan keyin dialogni yopadi
        });

        return AlertDialog(title: Text(title), content: Text(message));
      },
    );
  }
}

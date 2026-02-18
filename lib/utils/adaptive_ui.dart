// lib/utils/adaptive_ui.dart
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

class AdaptiveUI {
  // Check if platform is iOS
  static bool get isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  // Adaptive AppBar builder - FIXED: Added missing parameters and return type handling
  static PreferredSizeWidget buildAppBar({
    required BuildContext context,
    String? title,
    Widget? titleWidget,
    List<Widget>? actions,
    Color? backgroundColor,
    bool automaticallyImplyLeading = true,
    PreferredSizeWidget? leading,
  }) {
    if (isIOS) {
      return CupertinoNavigationBar(
        middle: titleWidget ?? (title != null ? Text(title) : null),
        trailing: actions != null && actions.isNotEmpty
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: actions,
              )
            : null,
        backgroundColor: backgroundColor,
        automaticallyImplyLeading: automaticallyImplyLeading,
      );
    } else {
      return AppBar(
        title: titleWidget ?? (title != null ? Text(title) : null),
        actions: actions,
        backgroundColor: backgroundColor,
        automaticallyImplyLeading: automaticallyImplyLeading,
        elevation: 0,
      );
    }
  }

  // Adaptive TextField - FIXED: Added missing parameters
  static Widget buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
    int? maxLines = 1,
    bool enabled = true,
    TextInputType? keyboardType,
  }) {
    if (isIOS) {
      return CupertinoTextField(
        controller: controller,
        placeholder: hintText,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CupertinoColors.systemGrey6,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: CupertinoColors.systemGrey4,
          ),
        ),
        onChanged: onChanged,
        prefix: prefixIcon != null
            ? Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  prefixIcon,
                  color: CupertinoColors.systemGrey,
                  size: 20,
                ),
              )
            : null,
        suffix: suffixIcon,
        maxLines: maxLines,
        enabled: enabled,
        keyboardType: keyboardType,
      );
    } else {
      return TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: Colors.grey[100],
        ),
        onChanged: onChanged,
        maxLines: maxLines,
        enabled: enabled,
        keyboardType: keyboardType,
      );
    }
  }

  // Adaptive Button - FIXED: Added proper Cupertino button style
  static Widget buildButton({
    required BuildContext context,
    required VoidCallback onPressed,
    required Widget child,
    Color? backgroundColor,
    EdgeInsets? padding,
    BorderRadius? borderRadius,
    bool isLoading = false,
  }) {
    if (isIOS) {
      return CupertinoButton(
        onPressed: isLoading ? null : onPressed,
        padding: padding ?? const EdgeInsets.all(12),
        color: backgroundColor,
        borderRadius: borderRadius?.resolve(TextDirection.ltr) ?? 
            BorderRadius.circular(8),
        child: isLoading 
            ? const CupertinoActivityIndicator()
            : child,
      );
    } else {
      return ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          padding: padding ?? const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(8),
          ),
        ),
        child: isLoading 
            ? const CircularProgressIndicator(color: Colors.white)
            : child,
      );
    }
  }

  // Adaptive Dialog - FIXED: Return type and parameter handling
  static Future<bool?> showAdaptiveDialog({
    required BuildContext context,
    required String title,
    required String content,
    String? confirmText,
    String? cancelText,
    bool isDestructive = false,
    VoidCallback? onConfirm,
  }) async {
    if (isIOS) {
      return await showCupertinoDialog<bool?>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            if (cancelText != null)
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context, false),
                child: Text(cancelText),
              ),
            CupertinoDialogAction(
              isDefaultAction: true,
              isDestructiveAction: isDestructive,
              onPressed: () {
                onConfirm?.call();
                Navigator.pop(context, true);
              },
              child: Text(confirmText ?? 'OK'),
            ),
          ],
        ),
      );
    } else {
      return await showDialog<bool?>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            if (cancelText != null)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(cancelText),
              ),
            ElevatedButton(
              onPressed: () {
                onConfirm?.call();
                Navigator.pop(context, true);
              },
              style: isDestructive
                  ? ElevatedButton.styleFrom(backgroundColor: Colors.red)
                  : null,
              child: Text(confirmText ?? 'OK'),
            ),
          ],
        ),
      );
    }
  }

  // Adaptive SnackBar - FIXED: Added proper ScaffoldMessenger handling
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }

  // Icons - FIXED: Added fallback icons
  static IconData get musicIcon => isIOS ? CupertinoIcons.music_note : Icons.music_note;
  static IconData get playIcon => isIOS ? CupertinoIcons.play : Icons.play_arrow;
  static IconData get pauseIcon => isIOS ? CupertinoIcons.pause : Icons.pause;
  static IconData get favoriteIcon => isIOS ? CupertinoIcons.heart : Icons.favorite;
  static IconData get searchIcon => isIOS ? CupertinoIcons.search : Icons.search;
  static IconData get videoIcon => isIOS ? CupertinoIcons.play_rectangle : Icons.video_library;
  static IconData get eventIcon => isIOS ? CupertinoIcons.calendar : Icons.event;
  static IconData get calendarIcon => isIOS ? CupertinoIcons.calendar_today : Icons.calendar_today;
  static IconData get locationIcon => isIOS ? CupertinoIcons.location_solid : Icons.location_on;
  static IconData get addIcon => isIOS ? CupertinoIcons.add_circled : Icons.add_circle;
  static IconData get deleteIcon => isIOS ? CupertinoIcons.delete : Icons.delete;
  static IconData get clearIcon => isIOS ? CupertinoIcons.clear : Icons.clear;
  static IconData get filterIcon => isIOS ? CupertinoIcons.slider_horizontal_3 : Icons.filter_list;
  static IconData get checkIcon => isIOS ? CupertinoIcons.checkmark_alt : Icons.check;
  static IconData get homeIcon => isIOS ? CupertinoIcons.house_fill : Icons.home;
  static IconData get profileIcon => isIOS ? CupertinoIcons.person_fill : Icons.person;
}
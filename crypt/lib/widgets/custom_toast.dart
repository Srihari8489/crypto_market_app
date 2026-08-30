import 'package:flutter/material.dart';

enum ToastType { success, danger, info, warning }

class AppToast {
  static void showSuccess(
    BuildContext context,
    String message, {
    String title = 'SUCCESS',
  }) {
    _showToast(
      context,
      title: title,
      message: message,
      type: ToastType.success,
    );
  }

  static void showDanger(
    BuildContext context,
    String message, {
    String title = 'REMOVED',
  }) {
    _showToast(
      context,
      title: title,
      message: message,
      type: ToastType.danger,
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    String title = 'INFO',
  }) {
    _showToast(
      context,
      title: title,
      message: message,
      type: ToastType.info,
    );
  }

  static void _showToast(
    BuildContext context, {
    required String title,
    required String message,
    required ToastType type,
  }) {
    Color primaryColor;
    Color bgColor;
    IconData icon;

    switch (type) {
      case ToastType.success:
        primaryColor = const Color(0xFF10B981); // Emerald Green
        bgColor = const Color(0xFFECFDF5);
        icon = Icons.check_circle_rounded;
        break;
      case ToastType.danger:
        primaryColor = const Color(0xFFEF4444); // Crimson Red
        bgColor = const Color(0xFFFEF2F2);
        icon = Icons.delete_sweep_rounded;
        break;
      case ToastType.warning:
        primaryColor = const Color(0xFFF59E0B); // Amber
        bgColor = const Color(0xFFFFFBEB);
        icon = Icons.warning_amber_rounded;
        break;
      case ToastType.info:
        primaryColor = const Color(0xFF6366F1); // Indigo
        bgColor = const Color(0xFFEEF2FF);
        icon = Icons.info_outline_rounded;
        break;
    }

    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top > 0 ? mediaQuery.padding.top : 24.0;
    // Calculate bottom margin to anchor the snackbar at the top
    final bottomMargin = mediaQuery.size.height - (topPadding + 115.0);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.only(
          bottom: bottomMargin > 50 ? bottomMargin : 20,
          left: 16,
          right: 16,
        ),
        behavior: SnackBarBehavior.floating,
        padding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: primaryColor.withValues(alpha: 0.4),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.28),
                blurRadius: 22,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon Badge with Accent
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  icon,
                  color: primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),

              // Bold Title and Message
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      message,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

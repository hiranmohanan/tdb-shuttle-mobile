import 'package:flutter/material.dart';

/// Let actions scroll with the content when the keyboard or large text
/// would otherwise leave too little room for the form.
class BookingDialog extends StatelessWidget {
  const BookingDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });
  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final stacked =
        MediaQuery.textScalerOf(context).scale(16) > 21 || height < 400;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      title: title,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          content,
          if (stacked) ...[const SizedBox(height: 16), ...actions],
        ],
      ),
      actions: stacked ? null : actions,
    );
  }
}

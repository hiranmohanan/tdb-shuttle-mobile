import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Leaves the button's tap, focus and disabled semantics with Material.
class ActionHint extends StatelessWidget {
  const ActionHint({super.key, required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.longPress,
      onTriggered: () {
        // Flutter already sends tooltip events to TalkBack on Android.
        if (Theme.of(context).platform == TargetPlatform.iOS &&
            MediaQuery.supportsAnnounceOf(context)) {
          SemanticsService.sendAnnouncement(
            View.of(context),
            message,
            Directionality.of(context),
          );
        }
      },
      child: child,
    );
  }
}

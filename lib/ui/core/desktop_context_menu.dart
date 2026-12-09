import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Remembers whether the last pointer was a mouse, so a text context menu can
/// pick its style.
///
/// On HarmonyOS the platform is `TargetPlatform.ohos`, which Flutter treats
/// like Android: a right-click opens the mobile toolbar above the selection,
/// even on a 2in1 PC.
class PointerKindTracker extends StatefulWidget {
  const PointerKindTracker({super.key, required this.builder});

  final Widget Function(BuildContext context, ValueGetter<bool> isMouse)
  builder;

  @override
  State<PointerKindTracker> createState() => _PointerKindTrackerState();
}

class _PointerKindTrackerState extends State<PointerKindTracker> {
  PointerDeviceKind _kind = PointerDeviceKind.mouse;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => _kind = event.kind,
      child: widget.builder(context, () => _kind == PointerDeviceKind.mouse),
    );
  }
}

/// A desktop context menu at the pointer with the shortcut of each item, or
/// the default toolbar for touch.
Widget buildTextContextMenu({
  required BuildContext context,
  required bool isMouse,
  required TextSelectionToolbarAnchors anchors,
  required List<ContextMenuButtonItem> items,
}) {
  if (!isMouse) {
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: anchors,
      buttonItems: items,
    );
  }
  final theme = Theme.of(context);
  return DesktopTextSelectionToolbar(
    anchor: anchors.primaryAnchor,
    children: [
      for (final item in items)
        DesktopTextSelectionToolbarButton(
          onPressed: item.onPressed,
          child: SizedBox(
            width: 160,
            child: Row(
              children: [
                Text(
                  AdaptiveTextSelectionToolbar.getButtonLabel(context, item),
                ),
                const Spacer(),
                Text(
                  _shortcuts[item.type] ?? '',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

const _shortcuts = {
  ContextMenuButtonType.cut: 'Ctrl+X',
  ContextMenuButtonType.copy: 'Ctrl+C',
  ContextMenuButtonType.paste: 'Ctrl+V',
  ContextMenuButtonType.selectAll: 'Ctrl+A',
};

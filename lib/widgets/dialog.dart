import 'package:flutter/material.dart'; // as material show showDialog, AlertDialog;

/// Application Modal Dialog
///
/// Example implementation:
///
/// ```dart
/// class MyStatefulModal extends StatefulWidget {
///   const MyStatefulModal({Key? key, required this.onConfirm}) : super(key: key);
///   final void Function(String) onConfirm;
///
///   @override
///   _MyStatefulModalState createState() => _MyStatefulModalState();
/// }
///
/// class _MyStatefulModalState extends State<MyStatefulModal> {
///   String myValue = '';
///
///   @override
///   Widget build(BuildContext context) {
///     return AppModal(
///       headingTitle: 'My Heading',
///       onConfirm: myValue.isNotEmpty
///           ? () {
///         widget.onConfirm(myValue);
///       }
///           : null,
///       content: RadioGroup(
///         items: const [OptionItem('1', 'One'), OptionItem('2', 'Two')],
///         onChanged: (String newValue) => setState(() {
///           myValue = newValue;
///         }),
///       ),
///     );
///   }
/// }
/// ```
///
/// See code example in [AppModalDialog] for instruction on triggering/dismissing the modal.
class AppModal extends StatelessWidget {
  const AppModal({
    super.key,
    required this.content,
    this.showCloseIconButton = true,
    this.headingTitle = '',
    this.title,
    this.textDismiss,
    this.textConfirm,
    this.keyConfirm,
    this.onConfirm,
    this.onDismiss,
    this.onClose,
    this.showDismissButton = true,
    this.showTitle = true,
    this.contentPadding,
    this.innerContentPadding,
    this.actionsPadding,
    this.titlePadding,
    this.showFooterDivider = true,
    this.showHeaderDivider = true,
    this.actions,
    this.insetPadding,
    this.shape,
    this.modalWidth,
    this.backgroundColor,
    this.elevation,
    this.actionsAlignment = MainAxisAlignment.spaceBetween,
    this.actionButtonWidth,
    this.fontSize,
  });

  /// Title for heading
  ///
  /// Not used when specifying a [title] widget
  final String headingTitle;

  /// Optional title widget
  final Widget? title;

  /// whether to show close icon in heading
  final bool showCloseIconButton;

  /// modal content
  final Widget content;

  /// Text for dismiss button
  final String? textDismiss;

  /// text for confirm button
  final String? textConfirm;

  final ValueKey<String>? keyConfirm;

  /// Function called when pressing confirm button
  ///
  /// Should generally call `context.dismissModal`
  final void Function()? onConfirm;

  /// Function called when pressing dismiss button
  ///
  /// Should generally call `context.dismissModal`
  final void Function()? onDismiss;

  /// Function called when pressing close button
  ///
  /// Should generally call `context.dismissModal`
  final void Function()? onClose;

  /// whether to show dismiss button in actions
  final bool showDismissButton;

  /// whether to show title
  final bool showTitle;

  /// inner content padding (within dividers)
  ///
  /// by default this applies vertical padding only
  final EdgeInsets? innerContentPadding;

  /// outer content padding (outside of dividers)
  ///
  /// by default this applies horizontal padding only
  final EdgeInsets? contentPadding;

  /// list of action buttons
  final List<Widget>? actions;

  /// insets for title
  final EdgeInsets? titlePadding;

  /// insets for actions
  final EdgeInsets? actionsPadding;

  final EdgeInsets? insetPadding;

  /// Whether to show footer divider
  final bool showFooterDivider;

  /// Whether to show header divider
  final bool showHeaderDivider;

  final RoundedRectangleBorder? shape;

  final Color? backgroundColor;

  final double? elevation;

  final MainAxisAlignment? actionsAlignment;

  // todo use beamer [ref](https://github.com/slovnicki/beamer/issues/276)
  /// Show themed modal dialog
  ///
  /// Leave [T] blank or specify to return in future once dialog is resolved.
  ///
  /// I.e.:
  ///
  /// ```dart
  /// AppModal.showModal(context, builder: (_) => MyModal());
  /// final MyResult = await AppModal.showDialog<MyResult>(context, builder: (_) => MyModal());
  /// ```
  static Future<T?> showModal<T>(
      BuildContext context, {
        required WidgetBuilder builder,
        bool barrierDismissible = true,
        bool useSafeArea = true,
        Color barrierColor = const Color(0x80ACB4C1),
      }) =>
      showDialog<T>(
        barrierColor: barrierColor,
        context: context,
        barrierDismissible: barrierDismissible,
        useSafeArea: useSafeArea,
        builder: builder,
      );

  static RoundedRectangleBorder get _shape => const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(
      Radius.circular(12),
    ),
  );

  /// horizontal margin around modal
  static const double insetHorizontal = 30;

  /// vertical margin around modal
  static const double insetVertical = 28;

  /// horizontal modal padding
  static const double paddingHorizontal = 20;

  /// vertical modal padding
  static const double paddingVertical = 20;

  /// vertical modal content padding
  static const double paddingContent = 14;

  ///Pass this width for tablet view
  final double? modalWidth;

  /// Action Button width
  final double? actionButtonWidth;

  /// Font Size of Action buttons
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = modalWidth ?? MediaQuery.of(context).size.width;
    return AlertDialog(
      insetPadding: insetPadding ??
          const EdgeInsets.symmetric(
            horizontal: insetHorizontal,
            vertical: insetVertical,
          ),

      // padding around title widget area
      titlePadding: titlePadding ??
          const EdgeInsets.fromLTRB(
            paddingHorizontal,
            paddingVertical,
            paddingHorizontal,

            // padding between title and Divider
            10,
          ),

      // padding around action buttons
      actionsPadding: actionsPadding ??
          const EdgeInsets.fromLTRB(
            paddingHorizontal,

            // padding between actions and Divider
            15,
            paddingHorizontal,
            paddingVertical,
          ),
      buttonPadding: EdgeInsets.zero,

      // padding around content
      contentPadding: contentPadding ??
          const EdgeInsets.symmetric(
            horizontal: paddingHorizontal,
          ),
      shape: shape ?? _shape,
      title: !showTitle
          ? null
          : (title ??
          ModalHeading(
            headingTitle,
            showCloseButton: showCloseIconButton,
            onDismiss: onClose,
          )),

      // provide loose constraints for shrink-wrapped list views
      content: SizedBox(
        width: screenWidth - insetHorizontal - paddingHorizontal,

        // wrap content in a top and bottom border
        child: Container(
          // padding between content and dividers
          padding: innerContentPadding ??
              const EdgeInsets.symmetric(vertical: paddingContent),
          decoration: BoxDecoration(
            border: Border(
              top: showHeaderDivider
                  ? const BorderSide(color: Color(0xFFD8D8D8))
                  : BorderSide.none,
              bottom: showFooterDivider
                  ? const BorderSide(color: Color(0xFFD8D8D8))
                  : BorderSide.none,
            ),
          ),
          child: content,
        ),
      ),

      // Dismiss and Confirm action buttons
      actionsAlignment: actionsAlignment,
      actions: actions,
      elevation: elevation,
      backgroundColor: backgroundColor ?? Colors.white,
      surfaceTintColor: Colors.white,
    );
  }

  /// dismiss simple modal
  static void dismiss(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).pop();
}

/// [BuildContext] extension for showing themed modal dialogs
extension AppModalDialog on BuildContext {
  /// Show themed modal dialog
  ///
  /// Leave [T] blank or specify to return in future once dialog is resolved.
  ///
  /// I.e.:
  ///
  /// ```dart
  /// context.showModal<void>((_) => MyModal());
  /// final MyModalResult = await context.showModal<MyResult>(()=> MyModal());
  /// ```
  Future<T?> showModal<T>(
      WidgetBuilder builder, {
        bool barrierDismissible = true,
        bool useSafeArea = true,
        Color barrierColor = const Color(0x80ACB4C1),
      }) =>
      AppModal.showModal(
        this,
        builder: builder,
        barrierDismissible: barrierDismissible,
        useSafeArea: useSafeArea,
        barrierColor: barrierColor,
      );

  /// dismiss simple app modal
  void dismissModal() => AppModal.dismiss(this);
}

/// Heading for modals
class ModalHeading extends StatelessWidget {
  const ModalHeading(
      this.text, {
        super.key,
        this.onDismiss,
        this.showCloseButton = false,
      });

  final String text;
  final bool showCloseButton;
  final void Function()? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize:18,
                color: Color(0xFF3D3D3D),
              ),
            ),
          ),
        ),
        if (showCloseButton)
          SizedBox(
            height: 22,
            width: 40,
            child: IconButton(
              padding: EdgeInsets.zero,
              alignment: Alignment.topCenter,
              icon: const Icon(
                Icons.close,
                color: Color(0xFF707070),
                size: 22,
              ),
              onPressed: onDismiss ??
                      () {
                    Navigator.of(context).pop();
                  },
            ),
          )
        else
          const SizedBox(),
      ],
    );
  }
}

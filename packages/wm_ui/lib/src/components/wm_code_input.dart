import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

class WmCodeInput extends StatefulWidget {
  const WmCodeInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.label = 'Verification code',
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController controller;
  final int length;
  final String label;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final error = widget.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: WmTypography.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpacing.sm),
        SizedBox(
          height: 56,
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: ListenableBuilder(
                    listenable:
                        Listenable.merge([widget.controller, _focusNode]),
                    builder: (context, _) => _Boxes(
                      text: widget.controller.text,
                      length: widget.length,
                      focused: _focusNode.hasFocus,
                      hasError: error != null,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: Semantics(
                    label: widget.label,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      enabled: widget.enabled,
                      autofocus: widget.autofocus,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      enableSuggestions: false,
                      autocorrect: false,
                      enableInteractiveSelection: false,
                      showCursor: false,
                      style: const TextStyle(color: Color(0x00000000)),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(widget.length),
                      ],
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                      ),
                      onChanged: (value) {
                        widget.onChanged?.call(value);
                        if (value.length == widget.length) {
                          widget.onCompleted?.call(value);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: WmSpacing.xs),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: WmTypography.caption.copyWith(color: c.error),
            ),
          ),
        ],
      ],
    );
  }
}

class _Boxes extends StatelessWidget {
  const _Boxes({
    required this.text,
    required this.length,
    required this.focused,
    required this.hasError,
  });

  final String text;
  final int length;
  final bool focused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final activeIndex = text.length < length ? text.length : length - 1;

    return Row(
      children: [
        for (var i = 0; i < length; i++) ...[
          if (i > 0) const SizedBox(width: WmSpacing.sm),
          Expanded(
            child: _Box(
              character: i < text.length ? text[i] : '',
              active: focused && i == activeIndex,
              hasError: hasError,
            ),
          ),
        ],
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.character,
    required this.active,
    required this.hasError,
  });

  final String character;
  final bool active;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final borderColor = hasError
        ? c.error
        : active
            ? c.textPrimary
            : c.border;

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: WmSpacing.xs),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.input),
        border: Border.all(
          color: borderColor,
          width: active || hasError ? 2 : 1,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          character,
          style: WmTypography.title.copyWith(
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
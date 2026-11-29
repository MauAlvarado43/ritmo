import 'package:flutter/material.dart';

// Inside the scroll viewport: outlined floating labels paint above their field.
const formScrollPadding = EdgeInsets.symmetric(vertical: 16);

/// Full-page form with one keyboard resize and a scrollable editing area.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });
  final Widget title, content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    // Dialog also applies keyboard insets. Let only this scaffold resize so
    // both the focused field and the actions retain room above the keyboard.
    resizeToAvoidBottomInset: true,
    appBar: AppBar(title: title, automaticallyImplyLeading: false),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                  child: GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: content,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 8,
                    children: actions,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

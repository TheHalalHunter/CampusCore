// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'package:campuscore_web/app/theme/app_theme.dart';

/// JS interop for the non-standard `beforeinstallprompt` event.
@JS()
@staticInterop
class _BeforeInstallPromptEvent {}

extension _BeforeInstallPromptEventExtension on _BeforeInstallPromptEvent {
  external JSPromise<JSObject> prompt();
}

/// A banner shown when the browser fires `beforeinstallprompt`.
///
/// Wraps [child] in a [Column]; the banner appears above the child while the
/// app is installable. Dismissed once per session (no persistence needed).
class InstallPromptBanner extends StatefulWidget {
  final Widget child;

  const InstallPromptBanner({super.key, required this.child});

  @override
  State<InstallPromptBanner> createState() => _InstallPromptBannerState();
}

class _InstallPromptBannerState extends State<InstallPromptBanner> {
  static bool _dismissedThisSession = false;

  bool _installable = false;
  _BeforeInstallPromptEvent? _promptEvent;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _listenForInstallPrompt();
    }
  }

  void _listenForInstallPrompt() {
    web.window.addEventListener(
      'beforeinstallprompt',
      (web.Event event) {
        event.preventDefault();
        if (!mounted || _dismissedThisSession) return;
        setState(() {
          _promptEvent = event as _BeforeInstallPromptEvent;
          _installable = true;
        });
      }.toJS,
    );

    web.window.addEventListener(
      'appinstalled',
      (web.Event _) {
        if (!mounted) return;
        setState(() {
          _installable = false;
          _promptEvent = null;
        });
      }.toJS,
    );
  }

  Future<void> _triggerInstall() async {
    final prompt = _promptEvent;
    if (prompt == null) return;
    prompt.prompt();
    setState(() {
      _installable = false;
      _dismissedThisSession = true;
      _promptEvent = null;
    });
  }

  void _dismiss() {
    setState(() {
      _installable = false;
      _dismissedThisSession = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_installable && !_dismissedThisSession)
          Material(
            color: AppColors.primary,
            elevation: 2,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.install_mobile,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Install CampusCore app for a better experience',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Nunito',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _triggerInstall,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white24,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Nunito',
                        ),
                      ),
                      child: const Text('Install'),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: _dismiss,
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                          minWidth: 32, minHeight: 32),
                      tooltip: 'Dismiss',
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}

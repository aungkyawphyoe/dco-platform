import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/storage/entry_preferences.dart';
import '../../../../core/theme/dco_tokens.dart';
import '../../../../core/widgets/dco_button.dart';
import '../../../../generated/app_localizations.dart';
import '../../account_security_providers.dart';
import '../session_controller.dart';
import 'auth_error_label.dart';
import 'auth_feedback.dart';

const _socialTileWidth = 64.0;

class SocialButtons extends ConsumerStatefulWidget {
  const SocialButtons({
    super.key,
    this.connect = false,
    this.onConnected,
    this.connectProvider,
    this.compactApple = false,
  });
  final bool connect;
  final String? connectProvider;
  final VoidCallback? onConnected;
  final bool compactApple;
  @override
  ConsumerState<SocialButtons> createState() => _SocialButtonsState();
}

class _SocialButtonsState extends ConsumerState<SocialButtons> {
  bool busy = false;
  String? error;
  Future<void> run(String provider) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final api = ref.read(accountSecurityProvider);
      final flow = await api.authorize(provider);
      if (!mounted) return;
      if (widget.connect) {
        ref.read(pendingSocialLinkProvider.notifier).state = flow;
        await api.request('/auth/social/link', flow);
        ref.read(pendingSocialLinkProvider.notifier).state = null;
        await ref.read(sessionControllerProvider.notifier).refreshAccount();
        widget.onConnected?.call();
        return;
      }
      var result = await api.request('/auth/social/complete', flow);
      if (!mounted) return;
      if (result['needs_account_choice'] == true) {
        final s = AppLocalizations.of(context)!;
        final create = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(s.authAccountChoice),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(s.authExistingAccount),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(s.authNewAccount),
              ),
            ],
          ),
        );
        if (create == null || !mounted) return;
        if (!create) {
          ref.read(pendingSocialLinkProvider.notifier).state = flow;
          context.go(AppRoutes.login);
          return;
        }
        try {
          result = await api.request('/auth/social/complete', {
            ...flow,
            'create_account': true,
          });
        } catch (_) {
          ref.read(pendingSocialLinkProvider.notifier).state = flow;
          rethrow;
        }
      }
      await ref
          .read(sessionControllerProvider.notifier)
          .acceptSocialSession(result, provider: provider);
    } catch (e) {
      if (mounted) setState(() => error = authFeedback(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final apple =
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.iOS &&
        widget.connectProvider != 'google';
    final showAppleTile = apple && !widget.connect && widget.compactApple;
    final tokens = context.tokens;
    final s = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null && error!.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.space.s3),
            child: AuthErrorLabel(message: error),
          ),
        if (busy) ...[
          LinearProgressIndicator(minHeight: 2),
          SizedBox(height: tokens.space.s3),
        ],
        if (widget.connect && widget.connectProvider != 'apple')
          DcoButton(
            key: const Key('social-google'),
            label: s.authConnectGoogle,
            icon: Icons.link,
            variant: DcoButtonVariant.secondary,
            onPressed: busy ? null : () => run('google'),
          )
        else if (!widget.connect)
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SocialTile(
                  key: const Key('social-google'),
                  label: s.authGoogle,
                  asset: 'assets/auth/google.svg',
                  square: showAppleTile,
                  onTap: busy ? null : () => run('google'),
                ),
                if (showAppleTile) ...[
                  SizedBox(width: tokens.space.s3),
                  SizedBox.square(
                    dimension: _socialTileWidth,
                    child: IconButton(
                      key: const Key('social-apple'),
                      tooltip: s.authApple,
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(tokens.radius.lg),
                        ),
                      ),
                      onPressed: busy ? null : () => run('apple'),
                      icon: Ink.image(
                        image: AssetImage(
                          dark
                              ? 'assets/auth/apple-button-white.png'
                              : 'assets/auth/apple-button-black.png',
                        ),
                        width: _socialTileWidth,
                        height: _socialTileWidth,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (apple && !showAppleTile) ...[
          SizedBox(height: tokens.space.s3),
          AbsorbPointer(
            absorbing: busy,
            child: SignInWithAppleButton(
              key: const Key('social-apple'),
              text: widget.connect ? s.authConnectApple : s.authApple,
              style: dark
                  ? SignInWithAppleButtonStyle.white
                  : SignInWithAppleButtonStyle.black,
              onPressed: () => run('apple'),
            ),
          ),
        ],
      ],
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({
    super.key,
    required this.label,
    required this.asset,
    required this.onTap,
    this.square = false,
  });

  final String label;
  final String asset;
  final VoidCallback? onTap;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final icon = SvgPicture.asset(asset, width: 26, height: 26);
    final radius = BorderRadius.circular(
      square ? tokens.radius.lg : tokens.radius.md,
    );
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Container(
            width: _socialTileWidth,
            height: square ? _socialTileWidth : null,
            padding: square
                ? EdgeInsets.zero
                : EdgeInsets.symmetric(
                    vertical: tokens.space.s4,
                    horizontal: tokens.space.s2,
                  ),
            decoration: BoxDecoration(
              color: tokens.background.card,
              borderRadius: radius,
              border: Border.all(color: tokens.border.subtle),
            ),
            child: square ? Center(child: icon) : icon,
          ),
        ),
      ),
    );
  }
}

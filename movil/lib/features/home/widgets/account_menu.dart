
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../profile/widgets/sign_in_card.dart';

class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        final email = authViewModel.user?.email;
        final avatarLabel = email != null && email.isNotEmpty
            ? email.substring(0, email.length >= 2 ? 2 : 1).toUpperCase()
            : null;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openAccountPanel(context),
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF171717),
                border: Border.all(
                  color: AppTheme.brand.withValues(alpha: 0.45),
                ),
              ),
              alignment: Alignment.center,
              child: authViewModel.isAuthenticated
                  ? Text(
                      avatarLabel ?? 'ME',
                      style: const TextStyle(
                        color: AppTheme.brand,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  : const Icon(
                      Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
            ),
          ),
        );
      },
    );
  }

  void _openAccountPanel(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF171717),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
                bottom: Radius.circular(24),
              ),
            ),
            child: Consumer<AuthViewModel>(
              builder: (context, authViewModel, child) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Tu cuenta',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                          },
                          icon: const Icon(Icons.close_rounded),
                          color: Colors.white70,
                          tooltip: 'Cerrar',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (authViewModel.isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Column(
                          children: [
                            CircularProgressIndicator(
                              color: AppTheme.brand,
                            ),
                            SizedBox(height: 14),
                            Text(
                              'Procesando tu solicitud...',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (authViewModel.isAuthenticated)
                      _AuthenticatedAccount(
                        authViewModel: authViewModel,
                        onSignOut: () async {
                          await authViewModel.signOut();

                          if (!sheetContext.mounted) return;

                          if (!authViewModel.isAuthenticated &&
                              authViewModel.error == null) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                      )
                    else
                      SignInCard(
                        authViewModel: authViewModel,
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _AuthenticatedAccount extends StatelessWidget {
  const _AuthenticatedAccount({
    required this.authViewModel,
    required this.onSignOut,
  });

  final AuthViewModel authViewModel;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final user = authViewModel.user;
    final email = user?.email ?? 'Cuenta autenticada';

    final displayName = user?.userMetadata?['full_name'] ??
        user?.userMetadata?['name'] ??
        'Usuario';

    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppTheme.brand.withValues(alpha: 0.12),
          child: const Icon(
            Icons.person_rounded,
            color: AppTheme.brand,
            size: 34,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          '¡Bienvenido!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          displayName.toString(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 13,
          ),
        ),
        if (authViewModel.error != null) ...[
          const SizedBox(height: 16),
          _AccountError(message: authViewModel.error!),
        ],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: authViewModel.isLoading ? null : onSignOut,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cerrar sesión'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountError extends StatelessWidget {
  const _AccountError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.redAccent,
          fontSize: 13,
        ),
      ),
    );
  }
}

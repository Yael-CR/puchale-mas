
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../widgets/authenticated_card.dart';
import '../widgets/sign_in_card.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  const Icon(
                    Icons.person_rounded,
                    color: AppTheme.brand,
                    size: 64,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Mi perfil',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Administra tu cuenta de Puchale+.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 36),
                  if (authViewModel.isAuthenticated)
                    AuthenticatedCard(
                      authViewModel: authViewModel,
                    )
                  else
                    SignInCard(
                      authViewModel: authViewModel,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

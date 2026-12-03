import 'package:bloc_with_native_auth/blocs/auth/auth_bloc.dart';
import 'package:bloc_with_native_auth/core/theme.dart';
import 'package:flutter/material.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key, required this.onAuthenticated});

  final VoidCallback onAuthenticated;

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(AuthChecked());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          widget.onAuthenticated();
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A1230), AppColors.bg, AppColors.bg],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        MediaQuery.of(context).size.height -
                        MediaQuery.of(context).padding.vertical -
                        48,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Brand(),
                      _AuthCard(state: state),
                      const Text(
                        'Built with Flutter . Bloc architecture showcase',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Brand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            border: Border.all(color: AppColors.primary.withOpacity(0.35)),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.layers_outlined,
            size: 36,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Bloc Showcase",
          style: TextStyle(
            color: AppColors.text,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({required this.state});
  final AuthState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AuthBloc>();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          if (state.status == AuthStatus.unknown) ...[
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 12),
            const Text(
              'Checking device security…',
              style: TextStyle(color: AppColors.textDim),
            ),
          ] else if (state.status == AuthStatus.locked) ...[
            _ringIcon(Icons.fingerprint, AppColors.primary),
            const SizedBox(height: 16),
            const Text(
              'Unlock to continue',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Authenticate with your face or fingerprint to access the app.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textDim, height: 1.4),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => bloc.add(AuthRequest()),
              icon: const Icon(Icons.lock_open),
              label: const Text('Unlock'),
            ),
          ] else if (state.status == AuthStatus.failed) ...[
            _ringIcon(Icons.error_outline, AppColors.danger),
            const SizedBox(height: 16),
            const Text(
              'Authentication failed',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textDim),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => bloc.add(AuthRequest()),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ] else if (state.status == AuthStatus.unsupported) ...[
            _ringIcon(Icons.warning_amber_outlined, AppColors.warning),
            const SizedBox(height: 16),
            const Text(
              'Device auth unavailable',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textDim),
            ),
          ],
        ],
      ),
    );
  }

  Widget _ringIcon(IconData icon, Color color) => Container(
    width: 96,
    height: 96,
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      border: Border.all(color: color.withOpacity(0.35)),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: color, size: 48),
  );
}

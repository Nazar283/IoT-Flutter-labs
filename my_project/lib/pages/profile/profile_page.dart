import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/validators/validators.dart';
import 'package:my_project/cubits/auth/auth_cubit.dart';
import 'package:my_project/cubits/auth/auth_state.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/widgets/confirm_dialog.dart';
import 'package:my_project/widgets/profile_body.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _isEditing = false;
  String? _nameError;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _cancelEdit(UserModel? user) {
    setState(() {
      _nameController.text = user?.fullName ?? '';
      _emailController.text = user?.email ?? '';
      _isEditing = false;
      _nameError = null;
      _emailError = null;
    });
  }

  Future<void> _saveChanges(UserModel current) async {
    final nameError = Validators.validateFullName(_nameController.text);
    final emailError = Validators.validateEmail(_emailController.text);
    setState(() {
      _nameError = nameError;
      _emailError = emailError;
    });
    if (nameError != null || emailError != null) {
      return;
    }
    final updated = current.copyWith(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim().toLowerCase(),
    );
    // ignore: use_build_context_synchronously
    if (!mounted) {
      return;
    }
    await context.read<AuthCubit>().updateProfile(updated);
    if (mounted) {
      setState(() => _isEditing = false);
    }
  }

  Future<void> _deleteAccount() async {
    final authCubit = context.read<AuthCubit>();
    final navigator = Navigator.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDialog(
        title: 'Delete Account',
        content:
            'Are you sure you want to delete your account? '
            'This cannot be undone.',
        confirmText: 'Delete',
        destructive: true,
      ),
    );
    if (confirm != true) {
      return;
    }
    await authCubit.deleteAccount();
    if (!mounted) {
      return;
    }
    await navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (ctx, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final isSaving = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            actions: [
              if (!_isEditing)
                IconButton(
                  onPressed: () => setState(() => _isEditing = true),
                  icon: const Icon(Icons.edit),
                )
              else
                IconButton(
                  onPressed: () => _cancelEdit(user),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          body: ProfileBody(
            user: user,
            isEditing: _isEditing,
            nameController: _nameController,
            emailController: _emailController,
            nameError: _nameError,
            emailError: _emailError,
            isSaving: isSaving,
            onSave: () => _saveChanges(user!),
            onDelete: _deleteAccount,
          ),
        );
      },
    );
  }
}

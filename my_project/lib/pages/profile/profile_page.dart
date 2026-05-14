import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/theme/theme_controller.dart';
import 'package:my_project/core/validators/validators.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/widgets/confirm_dialog.dart';
import 'package:my_project/widgets/profile_body.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    required this.themeController,
    required this.authService,
    super.key,
  });

  final ThemeController themeController;
  final AuthService authService;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _isEditing = false;
  String? _nameError;
  String? _emailError;
  bool _isSaving = false;

  UserModel? get _user => widget.authService.currentUser;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _user?.fullName ?? '');
    _emailController = TextEditingController(text: _user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _cancelEdit() {
    setState(() {
      _nameController.text = _user?.fullName ?? '';
      _emailController.text = _user?.email ?? '';
      _isEditing = false;
      _nameError = null;
      _emailError = null;
    });
  }

  Future<void> _saveChanges() async {
    final nameError = Validators.validateFullName(_nameController.text);
    final emailError = Validators.validateEmail(_emailController.text);
    setState(() {
      _nameError = nameError;
      _emailError = emailError;
    });
    if (nameError != null || emailError != null) return;
    setState(() => _isSaving = true);
    final updated = _user!.copyWith(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim().toLowerCase(),
    );
    await widget.authService.updateCurrentUser(updated);
    if (!mounted) return;
    setState(() {
      _isEditing = false;
      _isSaving = false;
    });
  }

  Future<void> _deleteAccount() async {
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
    if (confirm != true) return;
    await widget.authService.deleteCurrentUser();
    if (!mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
            IconButton(onPressed: _cancelEdit, icon: const Icon(Icons.close)),
        ],
      ),
      body: ProfileBody(
        user: _user,
        isEditing: _isEditing,
        nameController: _nameController,
        emailController: _emailController,
        nameError: _nameError,
        emailError: _emailError,
        isSaving: _isSaving,
        themeController: widget.themeController,
        onSave: _saveChanges,
        onDelete: _deleteAccount,
      ),
    );
  }
}

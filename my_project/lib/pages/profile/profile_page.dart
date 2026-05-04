import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/theme/theme_controller.dart';
import 'package:my_project/core/validators/validators.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/widgets/app_button.dart';
import 'package:my_project/widgets/app_text_field.dart';
import 'package:my_project/widgets/info_tile.dart';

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
      builder: (_) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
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
    final width = MediaQuery.of(context).size.width;
    final user = _user;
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
      body: Center(
        child: Container(
          width: width > 600 ? 500 : double.infinity,
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CircleAvatar(
                  radius: 40,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(height: 16),
                if (!_isEditing)
                  Center(
                    child: Text(
                      user?.fullName ?? '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else ...[
                  AppTextField(
                    hint: 'Full name',
                    controller: _nameController,
                    errorText: _nameError,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    hint: 'Email',
                    controller: _emailController,
                    errorText: _emailError,
                  ),
                  const SizedBox(height: 16),
                  if (_isSaving)
                    const Center(child: CircularProgressIndicator())
                  else
                    AppButton(text: 'Save changes', onPressed: _saveChanges),
                ],
                const SizedBox(height: 20),
                if (!_isEditing) ...[
                  InfoTile(
                    icon: Icons.email,
                    title: 'Email',
                    value: user?.email ?? '',
                  ),
                  const InfoTile(
                    icon: Icons.security,
                    title: 'Security Level',
                    value: 'End-to-End Encryption',
                  ),
                  const InfoTile(
                    icon: Icons.lock,
                    title: 'Protocol',
                    value: 'AES-256 + RSA',
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Dark Mode', style: TextStyle(fontSize: 16)),
                    AnimatedBuilder(
                      animation: widget.themeController,
                      builder: (_, _) => Switch(
                        value: widget.themeController.isDark,
                        onChanged: widget.themeController.toggleTheme,
                      ),
                    ),
                  ],
                ),
                if (!_isEditing) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _deleteAccount,
                    child: Text(
                      'Delete Account',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

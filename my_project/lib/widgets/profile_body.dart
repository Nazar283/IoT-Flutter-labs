import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_project/cubits/theme/theme_cubit.dart';
import 'package:my_project/domain/models/user_model.dart';
import 'package:my_project/widgets/app_button.dart';
import 'package:my_project/widgets/app_text_field.dart';
import 'package:my_project/widgets/info_tile.dart';

class ProfileBody extends StatelessWidget {
  const ProfileBody({
    required this.user,
    required this.isEditing,
    required this.nameController,
    required this.emailController,
    required this.nameError,
    required this.emailError,
    required this.isSaving,
    required this.onSave,
    required this.onDelete,
    super.key,
  });

  final UserModel? user;
  final bool isEditing;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final String? nameError;
  final String? emailError;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Center(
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
              if (!isEditing)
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
                  controller: nameController,
                  errorText: nameError,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  hint: 'Email',
                  controller: emailController,
                  errorText: emailError,
                ),
                const SizedBox(height: 16),
                if (isSaving)
                  const Center(child: CircularProgressIndicator())
                else
                  AppButton(text: 'Save changes', onPressed: onSave),
              ],
              const SizedBox(height: 20),
              if (!isEditing) ...[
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
                  BlocBuilder<ThemeCubit, ThemeMode>(
                    builder: (ctx, mode) => Switch(
                      value: mode == ThemeMode.dark,
                      onChanged: ctx.read<ThemeCubit>().toggle,
                    ),
                  ),
                ],
              ),
              if (!isEditing) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: onDelete,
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
    );
  }
}

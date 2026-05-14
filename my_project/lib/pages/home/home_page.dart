import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/cubits/auth/auth_cubit.dart';
import 'package:my_project/cubits/device/device_cubit.dart';
import 'package:my_project/cubits/device/device_state.dart';
import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/confirm_dialog.dart';
import 'package:my_project/widgets/device_form_dialog.dart';
import 'package:my_project/widgets/home_body.dart';
import 'package:my_project/widgets/shake_torch_listener.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // TextEditingController is an allowed exception for StatefulWidget
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<DeviceCubit>().load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showDeviceDialog([DeviceModel? device]) async {
    final result = await showDialog<DeviceModel>(
      context: context,
      builder: (_) => DeviceFormDialog(device: device),
    );
    if (result == null || !mounted) {
      return;
    }
    if (device == null) {
      await context.read<DeviceCubit>().add(result);
    } else {
      await context.read<DeviceCubit>().update(result);
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDialog(
        title: 'Sign out',
        content: 'Are you sure you want to sign out?',
        confirmText: 'Sign out',
      ),
    );
    if (confirm != true || !mounted) {
      return;
    }
    await context.read<AuthCubit>().logout();
    if (mounted) {
      await Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeviceCubit, DeviceState>(
      builder: (ctx, state) {
        final isSearching = state is DeviceLoaded && state.isSearching;
        return ShakeTorchListener(
          child: Scaffold(
            appBar: AppBar(
              title: isSearching
                  ? TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search devices…',
                        border: InputBorder.none,
                      ),
                      onChanged: (q) => context.read<DeviceCubit>().search(q),
                    )
                  : const Text('CipherLink IoT'),
              actions: [
                IconButton(
                  icon: Icon(isSearching ? Icons.close : Icons.search),
                  onPressed: () {
                    _searchController.clear();
                    context.read<DeviceCubit>().toggleSearch();
                  },
                ),
                IconButton(
                  onPressed: () => Navigator.pushNamed(ctx, AppRoutes.profile),
                  icon: const Icon(Icons.person),
                ),
                IconButton(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
            body: HomeBody(
              onEdit: _showDeviceDialog,
              onDelete: context.read<DeviceCubit>().delete,
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: _showDeviceDialog,
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
    );
  }
}

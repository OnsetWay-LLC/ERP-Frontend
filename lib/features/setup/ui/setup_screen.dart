import 'package:erp_system/constitem/const_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Ensure these imports point to your actual project paths
import 'package:erp_system/core/widgets/app_widgets.dart';
import 'package:erp_system/features/setup/cubit/setup_cubit.dart';
import 'package:erp_system/features/setup/cubit/setup_state.dart';
import 'package:erp_system/features/setup/data/setup_repository.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SetupCubit>().loadList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'إعداد العميل',
            subtitle: 'إدارة بيانات تثبيت العملاء وإعدادات الاتصال',
            action: AppButton(
              label: 'إضافة إعداد',
              icon: Icons.add_circle_outline,
              onPressed: () => _openForm(context, null),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(child: BlocConsumer<SetupCubit, SetupState>(
            listener: (ctx, state) {
              if (state is SetupActionSuccess) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppBrandColors.success,
                  behavior: SnackBarBehavior.floating,
                ));
                ctx.read<SetupCubit>().loadList();
              }
              if (state is SetupError) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppBrandColors.error,
                  behavior: SnackBarBehavior.floating,
                ));
              }
            },
            builder: (ctx, state) {
              if (state is SetupLoading) return const Center(child: CircularProgressIndicator());
              if (state is SetupError) return ErrorState(message: state.message, onRetry: () => ctx.read<SetupCubit>().loadList());
              if (state is SetupLoaded) return _buildGrid(ctx, state);
              return const EmptyState(message: 'لا توجد بيانات');
            },
          )),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, SetupLoaded state) {
    if (state.items.isEmpty) return const EmptyState(message: 'لا توجد إعدادات حتى الآن', icon: Icons.settings_outlined);
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420,
              childAspectRatio: 1.6,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: state.items.length,
            itemBuilder: (ctx, i) => _InstallCard(
              install: state.items[i],
              onEdit: () => _openForm(ctx, state.items[i]),
            ),
          ),
        ),
        if (state.meta.lastPage > 1)
          _Pager(meta: state.meta, onChanged: (p) => context.read<SetupCubit>().loadList(page: p)),
      ],
    );
  }

  void _openForm(BuildContext context, ClientInstallation? install) {
    showDialog(context: context, builder: (_) => BlocProvider.value(
      value: context.read<SetupCubit>(),
      child: _SetupFormDialog(install: install),
    ));
  }
}

class _InstallCard extends StatelessWidget {
  final ClientInstallation install;
  final VoidCallback onEdit;
  const _InstallCard({required this.install, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(install.databaseName.isNotEmpty ? install.databaseName : 'DB #${install.id}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppBrandColors.textPrimary), overflow: TextOverflow.ellipsis)),
            StatusBadge.fromStatus(install.installationStatus),
            const SizedBox(width: 4),
            IconButton(icon: const Icon(Icons.edit_outlined, size: 16), onPressed: onEdit, color: AppBrandColors.primary, tooltip: 'تعديل'),
          ]),
          const SizedBox(height: 8),
          _Row(icon: Icons.dns_outlined, label: install.serverHost.isNotEmpty ? '${install.serverHost}:${install.serverPort}' : '—'),
          _Row(icon: Icons.folder_outlined, label: install.backendPath.isNotEmpty ? install.backendPath : '—'),
          _Row(icon: Icons.devices_outlined, label: install.masterDeviceName.isNotEmpty ? install.masterDeviceName : '—'),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Row({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(children: [
        Icon(icon, size: 14, color: AppBrandColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}

class _Pager extends StatelessWidget {
  final dynamic meta;
  final ValueChanged<int> onChanged;
  const _Pager({required this.meta, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(icon: const Icon(Icons.chevron_right), onPressed: meta.currentPage > 1 ? () => onChanged(meta.currentPage - 1) : null),
        Text('${meta.currentPage} / ${meta.lastPage}', style: const TextStyle(fontSize: 13, color: AppBrandColors.textSecondary)),
        IconButton(icon: const Icon(Icons.chevron_left), onPressed: meta.currentPage < meta.lastPage ? () => onChanged(meta.currentPage + 1) : null),
      ]),
    );
  }
}

// ── Setup Form Dialog ─────────────────────────────────────────────────────────

class _SetupFormDialog extends StatefulWidget {
  final ClientInstallation? install;
  const _SetupFormDialog({required this.install});
  @override
  State<_SetupFormDialog> createState() => _SetupFormDialogState();
}

class _SetupFormDialogState extends State<_SetupFormDialog> {
  final _formKey     = GlobalKey<FormState>();
  final _reqIdCtrl   = TextEditingController();
  final _dbNameCtrl  = TextEditingController();
  final _hostCtrl    = TextEditingController();
  final _portCtrl    = TextEditingController();
  final _dbUserCtrl  = TextEditingController();
  final _dbPassCtrl  = TextEditingController();
  final _backCtrl    = TextEditingController();
  final _devCtrl     = TextEditingController();
  final _dateCtrl    = TextEditingController();
  String _status     = 'initialized';
  bool _showPass     = false;

  bool get _isEdit => widget.install != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final i = widget.install!;
      _reqIdCtrl.text  = '${i.licenseRequestId}';
      _dbNameCtrl.text = i.databaseName;
      _hostCtrl.text   = i.serverHost;
      _portCtrl.text   = '${i.serverPort}';
      _dbUserCtrl.text = i.databaseUsername;
      _backCtrl.text   = i.backendPath;
      _devCtrl.text    = i.masterDeviceName;
      _dateCtrl.text   = i.installedAt ?? '';
      _status          = i.installationStatus;
    }
  }

  @override
  void dispose() {
    for (final c in [_reqIdCtrl, _dbNameCtrl, _hostCtrl, _portCtrl, _dbUserCtrl, _dbPassCtrl, _backCtrl, _devCtrl, _dateCtrl]) { c.dispose(); }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context);
    if (_isEdit) {
      context.read<SetupCubit>().updateSetup(widget.install!.id, {
        'database_name': _dbNameCtrl.text,     'server_host': _hostCtrl.text,
        'server_port': _portCtrl.text,         'database_username': _dbUserCtrl.text,
        'backend_path': _backCtrl.text,        'master_device_name': _devCtrl.text,
        'installation_status': _status,        'installed_at': _dateCtrl.text,
        if (_dbPassCtrl.text.isNotEmpty) 'database_password': _dbPassCtrl.text,
      });
    } else {
      context.read<SetupCubit>().createSetup(
        licenseRequestId: int.parse(_reqIdCtrl.text),
        databaseName: _dbNameCtrl.text,     serverHost: _hostCtrl.text,
        serverPort: _portCtrl.text,         databaseUsername: _dbUserCtrl.text,
        databasePassword: _dbPassCtrl.text, backendPath: _backCtrl.text,
        masterDeviceName: _devCtrl.text,    installationStatus: _status,
        installedAt: _dateCtrl.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_isEdit ? 'تعديل الإعداد' : 'إضافة إعداد جديد',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppBrandColors.textPrimary)),
                const SizedBox(height: 20),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(children: [
                      if (!_isEdit) ...[
                        AppTextField(controller: _reqIdCtrl, label: 'معرّف طلب الترخيص', keyboardType: TextInputType.number,
                            validator: (v) => int.tryParse(v ?? '') == null ? 'رقم صحيح مطلوب' : null),
                        const SizedBox(height: 12),
                      ],
                      AppTextField(controller: _dbNameCtrl, label: 'اسم قاعدة البيانات', prefixIcon: Icons.storage_outlined,
                          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: AppTextField(controller: _hostCtrl, label: 'Server Host', prefixIcon: Icons.dns_outlined,
                            validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null)),
                        const SizedBox(width: 12),
                        SizedBox(width: 120, child: AppTextField(controller: _portCtrl, label: 'Port', keyboardType: TextInputType.number)),
                      ]),
                      const SizedBox(height: 12),
                      AppTextField(controller: _dbUserCtrl, label: 'اسم مستخدم DB', prefixIcon: Icons.person_outline),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _dbPassCtrl,
                        label: _isEdit ? 'كلمة مرور DB (اختياري)' : 'كلمة مرور DB',
                        prefixIcon: Icons.lock_outline,
                        obscureText: !_showPass,
                        suffix: IconButton(icon: Icon(_showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18), onPressed: () => setState(() => _showPass = !_showPass)),
                      ),
                      const SizedBox(height: 12),
                      AppTextField(controller: _backCtrl, label: 'مسار الـ Backend', prefixIcon: Icons.folder_outlined),
                      const SizedBox(height: 12),
                      AppTextField(controller: _devCtrl, label: 'اسم الجهاز الرئيسي', prefixIcon: Icons.devices_outlined),
                      const SizedBox(height: 12),
                      AppTextField(controller: _dateCtrl, label: 'تاريخ التثبيت', prefixIcon: Icons.calendar_today_outlined,
                          hint: '2025-01-01 00:00:00'),
                      const SizedBox(height: 12),
                      AppDropdown<String>(
                        value: _status,
                        label: 'حالة التثبيت',
                        items: const [
                          DropdownMenuItem(value: 'initialized',   child: Text('مُهيَّأ')),
                          DropdownMenuItem(value: 'active',        child: Text('نشط')),
                          DropdownMenuItem(value: 'inactive',      child: Text('غير نشط')),
                          DropdownMenuItem(value: 'pending',       child: Text('معلّق')),
                        ],
                        onChanged: (v) => setState(() => _status = v!),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: AppButton(label: 'إلغاء', onPressed: () => Navigator.pop(context), outlined: true, color: AppBrandColors.textSecondary)),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton(label: _isEdit ? 'حفظ التعديلات' : 'إنشاء الإعداد', onPressed: _submit, icon: _isEdit ? Icons.save_outlined : Icons.add_circle_outline)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

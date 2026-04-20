// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Ensure these imports match your actual project paths
import 'package:erp_system/core/widgets/app_widgets.dart';
import 'package:erp_system/features/admins/cubit/admins_cubit.dart';
import 'package:erp_system/features/admins/cubit/admins_state.dart';
import 'package:erp_system/features/auth/data/auth_repository.dart';


class AdminsScreen extends StatefulWidget {
  const AdminsScreen({super.key});
  @override
  State<AdminsScreen> createState() => _AdminsScreenState();
}

class _AdminsScreenState extends State<AdminsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AdminsCubit>().loadList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'إدارة المشرفين',
            subtitle: 'قائمة جميع مشرفي المنصة',
            action: AppButton(
              label: 'إضافة مشرف',
              icon: Icons.person_add_outlined,
              onPressed: () => _openForm(context, null),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(child: BlocConsumer<AdminsCubit, AdminsState>(
            listener: (ctx, state) {
              if (state is AdminsActionSuccess) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppBrandColors.success,
                  behavior: SnackBarBehavior.floating,
                ));
                ctx.read<AdminsCubit>().loadList();
              }
              if (state is AdminsError) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppBrandColors.error,
                  behavior: SnackBarBehavior.floating,
                ));
              }
            },
            builder: (ctx, state) {
              if (state is AdminsLoading) return const Center(child: CircularProgressIndicator());
              if (state is AdminsError) return ErrorState(message: state.message, onRetry: () => ctx.read<AdminsCubit>().loadList());
              if (state is AdminsLoaded) return _buildTable(ctx, state);
              return const EmptyState(message: 'لا توجد بيانات');
            },
          )),
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context, AdminsLoaded state) {
    if (state.items.isEmpty) return const EmptyState(message: 'لا يوجد مشرفون حتى الآن', icon: Icons.manage_accounts_outlined);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: AppBrandColors.surface,
              border: Border(bottom: BorderSide(color: AppBrandColors.border)),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(children: [
              Expanded(flex: 3, child: _th('الاسم')),
              Expanded(flex: 3, child: _th('البريد الإلكتروني')),
              Expanded(flex: 2, child: _th('الدور')),
              Expanded(flex: 1, child: _th('الحالة')),
              const SizedBox(width: 80),
            ]),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: state.items.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: AppBrandColors.border),
              itemBuilder: (ctx, i) => _AdminRow(
                admin: state.items[i],
                onEdit:   () => _openForm(ctx, state.items[i]),
                onDelete: () => _deleteAdmin(ctx, state.items[i]),
              ),
            ),
          ),
          // Pagination
          if (state.meta.lastPage > 1) _Pagination(meta: state.meta, onPageChanged: (p) => context.read<AdminsCubit>().loadList(page: p)),
        ],
      ),
    );
  }

  Widget _th(String t) => Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppBrandColors.textSecondary, letterSpacing: 0.3));

  Future<void> _deleteAdmin(BuildContext context, AdminModel admin) async {
    final ok = await showConfirmDialog(context, title: 'حذف المشرف', message: 'هل أنت متأكد من حذف "${admin.name}"؟');
    if (ok && context.mounted) context.read<AdminsCubit>().deleteAdmin(admin.id);
  }

  void _openForm(BuildContext context, AdminModel? admin) {
    showDialog(context: context, builder: (_) => BlocProvider.value(
      value: context.read<AdminsCubit>(),
      child: _AdminFormDialog(admin: admin),
    ));
  }
}

class _AdminRow extends StatelessWidget {
  final AdminModel admin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _AdminRow({required this.admin, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        Expanded(flex: 3, child: Row(children: [
          CircleAvatar(radius: 16, backgroundColor: AppBrandColors.primary.withOpacity(0.12),
              child: Text(admin.name.isNotEmpty ? admin.name[0].toUpperCase() : 'A',
                  style: TextStyle(color: AppBrandColors.primary, fontWeight: FontWeight.w700, fontSize: 13))),
          const SizedBox(width: 10),
          Expanded(child: Text(admin.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppBrandColors.textPrimary), overflow: TextOverflow.ellipsis)),
        ])),
        Expanded(flex: 3, child: Text(admin.email, style: const TextStyle(fontSize: 13, color: AppBrandColors.textSecondary), overflow: TextOverflow.ellipsis)),
        Expanded(flex: 2, child: Text(admin.roleLabel, style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary))),
        Expanded(flex: 1, child: StatusBadge.fromBool(admin.isActive)),
        SizedBox(width: 80, child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          IconButton(onPressed: onEdit,   icon: const Icon(Icons.edit_outlined,  size: 18), color: AppBrandColors.primary, tooltip: 'تعديل'),
          IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, size: 18), color: AppBrandColors.error,   tooltip: 'حذف'),
        ])),
      ]),
    );
  }
}

class _Pagination extends StatelessWidget {
  final dynamic meta;
  final ValueChanged<int> onPageChanged;
  const _Pagination({required this.meta, required this.onPageChanged});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppBrandColors.border)),
      ),
      child: Row(children: [
        Text('الصفحة ${meta.currentPage} من ${meta.lastPage}  (${meta.total} سجل)',
            style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary)),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: meta.currentPage > 1 ? () => onPageChanged(meta.currentPage - 1) : null,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: meta.currentPage < meta.lastPage ? () => onPageChanged(meta.currentPage + 1) : null,
        ),
      ]),
    );
  }
}

// ── Admin Form Dialog ─────────────────────────────────────────────────────────

class _AdminFormDialog extends StatefulWidget {
  final AdminModel? admin;
  const _AdminFormDialog({required this.admin});
  @override
  State<_AdminFormDialog> createState() => _AdminFormDialogState();
}

class _AdminFormDialogState extends State<_AdminFormDialog> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  String _role     = 'support_admin';
  bool   _isActive = true;
  bool   _showPass = false;

  bool get _isEdit => widget.admin != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _nameCtrl.text  = widget.admin!.name;
      _emailCtrl.text = widget.admin!.email;
      _role           = widget.admin!.role;
      _isActive       = widget.admin!.isActive;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context);
    if (_isEdit) {
      final body = <String, dynamic>{'name': _nameCtrl.text.trim(), 'role': _role, 'is_active': _isActive};
      if (_passCtrl.text.isNotEmpty) body['password'] = _passCtrl.text;
      context.read<AdminsCubit>().updateAdmin(widget.admin!.id, body);
    } else {
      context.read<AdminsCubit>().createAdmin(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        role: _role,
        isActive: _isActive,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_isEdit ? 'تعديل المشرف' : 'إضافة مشرف جديد',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppBrandColors.textPrimary)),
                const SizedBox(height: 20),
                AppTextField(controller: _nameCtrl, label: 'الاسم الكامل', prefixIcon: Icons.person_outline,
                    validator: (v) => v == null || v.trim().isEmpty ? 'الاسم مطلوب' : null),
                const SizedBox(height: 14),
                if (!_isEdit) ...[
                  AppTextField(controller: _emailCtrl, label: 'البريد الإلكتروني', prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'البريد مطلوب';
                        if (!v.contains('@')) return 'بريد غير صالح';
                        return null;
                      }),
                  const SizedBox(height: 14),
                ],
                AppTextField(
                  controller: _passCtrl,
                  label: _isEdit ? 'كلمة مرور جديدة (اختياري)' : 'كلمة المرور',
                  prefixIcon: Icons.lock_outline,
                  obscureText: !_showPass,
                  suffix: IconButton(icon: Icon(_showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18), onPressed: () => setState(() => _showPass = !_showPass)),
                  validator: _isEdit ? null : (v) => v == null || v.length < 6 ? 'يجب أن تكون 6 أحرف على الأقل' : null,
                ),
                const SizedBox(height: 14),
                AppDropdown<String>(
                  value: _role,
                  label: 'الدور',
                  items: const [
                    DropdownMenuItem(value: 'onsetwayadmin', child: Text('Super Admin')),
                    DropdownMenuItem(value: 'support_admin', child: Text('Support Admin')),
                  ],
                  onChanged: (v) => setState(() => _role = v!),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  const Text('نشط', style: TextStyle(fontSize: 13, color: AppBrandColors.textPrimary)),
                  const Spacer(),
                  Switch.adaptive(value: _isActive, onChanged: (v) => setState(() => _isActive = v), activeColor: AppBrandColors.success),
                ]),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: AppButton(label: 'إلغاء', onPressed: () => Navigator.pop(context), outlined: true, color: AppBrandColors.textSecondary)),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton(label: _isEdit ? 'حفظ التعديلات' : 'إنشاء المشرف', onPressed: _submit, icon: _isEdit ? Icons.save_outlined : Icons.person_add_outlined)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

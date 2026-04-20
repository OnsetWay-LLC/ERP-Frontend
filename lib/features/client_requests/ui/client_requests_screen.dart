// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// Colors resolved via AppColors — textPrimary/textSecondary/primary/border etc.
import 'package:erp_system/constitem/const_colors.dart';
import 'package:erp_system/core/widgets/app_widgets.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';
import 'package:erp_system/features/client_requests/cubit/client_request_cubit.dart';
import 'package:erp_system/features/client_requests/cubit/client_request_state.dart';
import 'package:erp_system/features/client_requests/data/client_request_repository.dart';

class ClientRequestsScreen extends StatefulWidget {
  const ClientRequestsScreen({super.key});
  @override State<ClientRequestsScreen> createState() => _ClientRequestsScreenState();
}

class _ClientRequestsScreenState extends State<ClientRequestsScreen> {
  final _searchCtrl = TextEditingController();
  String? _statusFilter;

  static const _statusOptions = [
    (value: null,             label: 'الكل'),
    (value: 'pending',        label: 'في الانتظار'),
    (value: 'email_verified', label: 'البريد مُفعّل'),
    (value: 'activated',      label: 'مُفعّل'),
  ];

  @override
  void initState() {
    super.initState();
    context.read<ClientRequestCubit>().load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search() {
    context.read<ClientRequestCubit>().load(
      search:       _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
      statusFilter: _statusFilter,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientRequestCubit, ClientRequestState>(
      listener: (ctx, state) {
        if (state is ClientRequestActionSuccess) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ));
        }
        if (state is ClientRequestError) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ));
        }
      },
      builder: (ctx, state) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──────────────────────────────────────────────────────
              Row(children: [
                const Icon(Icons.people_alt_outlined, color: AppColors.primary, size: 24),
                const SizedBox(width: AppSpacing.xs),
                const Expanded(child: Text('طلبات العملاء', style: TextStyle(fontSize: AppTypography.headingMd, fontWeight: AppTypography.bold, color: AppColors.primary))),
                AppButton(
                  label: 'عميل جديد',
                  icon: Icons.add,
                  onPressed: () => _showFormDialog(context),
                  compact: true,
                ),
              ]),
              const SizedBox(height: AppSpacing.lg),

              // ── Filters ──────────────────────────────────────────────────────
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                      hintText: 'بحث باسم الشركة أو البريد...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                DropdownButton<String?>(
                  value: _statusFilter,
                  hint: const Text('الحالة'),
                  items: _statusOptions.map((o) => DropdownMenuItem<String?>(value: o.value, child: Text(o.label))).toList(),
                  onChanged: (v) { setState(() => _statusFilter = v); _search(); },
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton(icon: const Icon(Icons.refresh), tooltip: 'تحديث', onPressed: _search),
              ]),
              const SizedBox(height: AppSpacing.lg),

              // ── Content ──────────────────────────────────────────────────────
              Expanded(child: _buildBody(state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(ClientRequestState state) {
    if (state is ClientRequestLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is ClientRequestLoaded) {
      if (state.items.isEmpty) {
        return const Center(child: Text('لا توجد طلبات', style: TextStyle(color: AppColors.textSecondary)));
      }
      return Column(
        children: [
          Expanded(child: _buildTable(state.items)),
          const SizedBox(height: AppSpacing.md),
          _PaginationBar(meta: state.meta, onPage: (p) => context.read<ClientRequestCubit>().load(page: p, search: state.search, statusFilter: state.statusFilter)),
        ],
      );
    }
    if (state is ClientRequestError) {
      return Center(child: Text(state.message, style: const TextStyle(color: AppColors.error)));
    }
    return const SizedBox.shrink();
  }

  Widget _buildTable(List<ClientRequest> items) {
    return SingleChildScrollView(
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(1.5),
            1: FlexColumnWidth(1.5),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(1.2),
            4: FlexColumnWidth(1),
            5: FixedColumnWidth(110),
          },
          children: [
            _headerRow(['الشركة', 'المسؤول', 'البريد', 'الهاتف', 'الحالة', 'إجراءات']),
            ...items.map((r) => _dataRow(r)),
          ],
        ),
      ),
    );
  }

  TableRow _headerRow(List<String> cols) {
    return TableRow(
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.06), borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.md))),
      children: cols.map((c) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Text(c, style: const TextStyle(fontWeight: AppTypography.bold, fontSize: AppTypography.labelSm, color: AppColors.primary)),
      )).toList(),
    );
  }

  TableRow _dataRow(ClientRequest r) {
    return TableRow(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border.withOpacity(0.4)))),
      children: [
        _cell(r.companyName),
        _cell(r.ownerName),
        _cell(r.email, small: true),
        _cell(r.phone),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
          child: _statusBadge(r.status),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
          child: Row(children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
              tooltip: 'تعديل',
              onPressed: () => _showFormDialog(context, request: r),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(6),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
              tooltip: 'حذف',
              onPressed: () => _confirmDelete(context, r),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(6),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _cell(String text, {bool small = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    child: Text(text, style: TextStyle(fontSize: small ? AppTypography.labelSm : AppTypography.bodySm, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
  );

  Widget _statusBadge(String status) {
    final colors = AppColors.getStatusColors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Text(_statusLabel(status), style: TextStyle(color: colors.foreground, fontSize: AppTypography.labelXs, fontWeight: AppTypography.semiBold)),
    );
  }

  String _statusLabel(String s) => switch (s) {
    'pending'        => 'في الانتظار',
    'email_verified' => 'بريد مُفعّل',
    'activated'      => 'مُفعّل',
    _                => s,
  };

  // ── Dialogs ────────────────────────────────────────────────────────────────

  void _showFormDialog(BuildContext ctx, {ClientRequest? request}) {
    showDialog(context: ctx, builder: (_) => BlocProvider.value(
      value: ctx.read<ClientRequestCubit>(),
      child: _ClientRequestDialog(request: request),
    ));
  }

  Future<void> _confirmDelete(BuildContext ctx, ClientRequest r) async {
    final ok = await showConfirmDialog(ctx, title: 'حذف الطلب', message: 'سيتم حذف طلب "${r.companyName}" نهائياً.', confirmLabel: 'حذف');
    if (ok && ctx.mounted) ctx.read<ClientRequestCubit>().delete(r.id);
  }
}

// =============================================================================
// Dialog
// =============================================================================

class _ClientRequestDialog extends StatefulWidget {
  final ClientRequest? request;
  const _ClientRequestDialog({this.request});
  @override State<_ClientRequestDialog> createState() => _ClientRequestDialogState();
}

class _ClientRequestDialogState extends State<_ClientRequestDialog> {
  final _formKey      = GlobalKey<FormState>();
  late final _company = TextEditingController(text: widget.request?.companyName);
  late final _owner   = TextEditingController(text: widget.request?.ownerName);
  late final _email   = TextEditingController(text: widget.request?.email);
  late final _phone   = TextEditingController(text: widget.request?.phone);
  late final _notes   = TextEditingController(text: widget.request?.notes);
  late final _reqAt   = TextEditingController(text: widget.request?.requestedAt ?? DateTime.now().toIso8601String().substring(0, 19).replaceFirst('T', ' '));
  late String _status = widget.request?.status ?? 'pending';

  @override
  void dispose() {
    _company.dispose(); _owner.dispose(); _email.dispose();
    _phone.dispose(); _notes.dispose(); _reqAt.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<ClientRequestCubit>();
    if (widget.request == null) {
      cubit.create(
        companyName: _company.text.trim(), ownerName: _owner.text.trim(),
        email: _email.text.trim(), phone: _phone.text.trim(),
        status: _status, requestedAt: _reqAt.text.trim(),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      );
    } else {
      cubit.update(widget.request!.id,
        companyName: _company.text.trim(), ownerName: _owner.text.trim(),
        email: _email.text.trim(), phone: _phone.text.trim(),
        status: _status, notes: _notes.text.trim(),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.request != null;
    return AlertDialog(
      title: Text(isEdit ? 'تعديل الطلب' : 'طلب عميل جديد'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AppTextField(controller: _company, label: 'اسم الشركة', prefixIcon: Icons.business_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null),
              const SizedBox(height: AppSpacing.md),
              AppTextField(controller: _owner, label: 'اسم المسؤول', prefixIcon: Icons.person_outline,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null),
              const SizedBox(height: AppSpacing.md),
              AppTextField(controller: _email, label: 'البريد الإلكتروني', prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@')) ? 'بريد غير صالح' : null),
              const SizedBox(height: AppSpacing.md),
              AppTextField(controller: _phone, label: 'الهاتف', prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: AppSpacing.md),
              AppTextField(controller: _notes, label: 'ملاحظات (اختياري)', prefixIcon: Icons.note_outlined, maxLines: 2),
              const SizedBox(height: AppSpacing.md),
              if (!isEdit) AppTextField(controller: _reqAt, label: 'تاريخ الطلب', prefixIcon: Icons.calendar_today_outlined),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: 'الحالة', border: OutlineInputBorder(), isDense: true),
                items: const [
                  DropdownMenuItem(value: 'pending',        child: Text('في الانتظار')),
                  DropdownMenuItem(value: 'email_verified', child: Text('بريد مُفعّل')),
                  DropdownMenuItem(value: 'activated',      child: Text('مُفعّل')),
                ],
                onChanged: (v) => setState(() => _status = v ?? 'pending'),
              ),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        AppButton(label: isEdit ? 'حفظ التغييرات' : 'إنشاء الطلب', onPressed: _submit, compact: true, icon: isEdit ? Icons.save_outlined : Icons.add),
      ],
    );
  }
}

// =============================================================================
// Pagination Bar
// =============================================================================

class _PaginationBar extends StatelessWidget {
  final PaginationMeta meta;
  final void Function(int) onPage;
  const _PaginationBar({required this.meta, required this.onPage});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      IconButton(icon: const Icon(Icons.chevron_right), onPressed: meta.currentPage > 1 ? () => onPage(meta.currentPage - 1) : null),
      Text('${meta.currentPage} / ${meta.lastPage}', style: const TextStyle(fontSize: AppTypography.bodySm)),
      IconButton(icon: const Icon(Icons.chevron_left), onPressed: meta.currentPage < meta.lastPage ? () => onPage(meta.currentPage + 1) : null),
    ]);
  }
}

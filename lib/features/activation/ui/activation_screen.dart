import 'package:erp_system/constitem/const_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Ensure these imports match your actual project paths
import 'package:erp_system/core/widgets/app_widgets.dart';
import 'package:erp_system/features/activation/cubit/activation_cubit.dart';
import 'package:erp_system/features/activation/cubit/activation_state.dart';
import 'package:erp_system/features/activation/data/activation_repository.dart';


class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});
  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(() {
      if (_tabs.indexIsChanging) return;
      if (_tabs.index == 0) context.read<ActivationCubit>().loadRequests();
      if (_tabs.index == 1) context.read<ActivationCubit>().loadLicenses();
    });
    context.read<ActivationCubit>().loadRequests();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ActivationCubit, ActivationState>(
      listener: _handleState,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'التفعيل والتراخيص',
              subtitle: 'إدارة طلبات التفعيل ورموز التراخيص',
              action: _ActionButtons(cubit: context.read<ActivationCubit>()),
            ),
            const SizedBox(height: 20),

            // ── Tabs ──────────────────────────────────────────────────────
            AppCard(
              padding: EdgeInsets.zero,
              child: TabBar(
                controller: _tabs,
                labelColor: AppBrandColors.primary,
                unselectedLabelColor: AppBrandColors.textSecondary,
                indicatorColor: AppBrandColors.primary,
                indicatorWeight: 3,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: const [
                  Tab(icon: Icon(Icons.list_alt_outlined, size: 18), text: 'طلبات التراخيص'),
                  Tab(icon: Icon(Icons.verified_user_outlined, size: 18), text: 'التراخيص'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Content ───────────────────────────────────────────────────
            Expanded(child: BlocBuilder<ActivationCubit, ActivationState>(
              builder: (ctx, state) {
                if (state is ActivationLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ActivationError) {
                  return ErrorState(
                    message: state.message,
                    onRetry: () {
                      if (_tabs.index == 0) ctx.read<ActivationCubit>().loadRequests();
                      else ctx.read<ActivationCubit>().loadLicenses();
                    },
                  );
                }
                if (state is ActivationRequestsLoaded) return _RequestsTab(requests: state.requests, meta: state.meta);
                if (state is ActivationLicensesLoaded) return _LicensesTab(licenses: state.licenses, meta: state.meta);
                return const EmptyState(message: 'اختر تبويباً لعرض البيانات');
              },
            )),
          ],
        ),
      ),
    );
  }

  void _handleState(BuildContext ctx, ActivationState state) {
    if (state is ActivationError) {
      _snack(ctx, state.message, AppBrandColors.error);
    }
    if (state is ActivationTokenGenerated) {
      _showGeneratedDialog(ctx, token: state.token);
    }
    if (state is ActivationRenewalGenerated) {
      _showRenewalDialog(ctx, token: state.token);
    }
    if (state is ActivationTokenSent) {
      _showSentDialog(ctx, result: state.result);
    }
    if (state is ActivationTokenVerified) {
      _showVerifiedDialog(ctx, result: state.result);
    }
  }

  void _snack(BuildContext ctx, String msg, Color color) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating));
  }

  // ── Result dialogs ────────────────────────────────────────────────────────

  void _showGeneratedDialog(BuildContext ctx, {required LicenseToken token}) {
    showDialog(context: ctx, builder: (_) => _TokenResultDialog(
      title: 'تم توليد رمز التفعيل',
      icon: Icons.key,
      iconColor: AppBrandColors.primary,
      rows: [
        _R('License ID', '${token.licenseId}'),
        _R('نوع المدة', _durationLabel(token.durationType)),
        _R('الحالة', token.status),
        _R('ينتهي في', token.tokenExpiresAt),
      ],
      tokenValue: token.activationToken,
    ));
  }

  void _showRenewalDialog(BuildContext ctx, {required RenewalToken token}) {
    showDialog(context: ctx, builder: (_) => _TokenResultDialog(
      title: 'تم توليد رمز التجديد',
      icon: Icons.autorenew,
      iconColor: AppBrandColors.iceBlueDark,
      rows: [
        _R('License ID', '${token.licenseId}'),
        if (token.parentLicenseId != null) _R('Parent License', '${token.parentLicenseId}'),
        _R('نوع الترخيص', token.licenseType),
        _R('نوع المدة', _durationLabel(token.durationType)),
        _R('الحالة', token.status),
        _R('ينتهي في', token.tokenExpiresAt),
      ],
      tokenValue: token.activationToken,
    ));
  }

  void _showSentDialog(BuildContext ctx, {required SendTokenResult result}) {
    showDialog(context: ctx, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(children: [
        const Icon(Icons.send, color: Color(0xFF0D3D6B)), const SizedBox(width: 8),
        const Text('تم الإرسال بنجاح', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _R('License ID', '${result.licenseId}'),
        _R('البريد', result.email),
        _R('الحالة', result.status),
        _R('أُرسل في', result.sentAt),
      ]),
      actions: [ElevatedButton(
        onPressed: () => Navigator.pop(ctx),
        style: ElevatedButton.styleFrom(backgroundColor: AppBrandColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        child: const Text('حسناً', style: TextStyle(color: Colors.white)),
      )],
    ));
  }

  void _showVerifiedDialog(BuildContext ctx, {required VerifyTokenResult result}) {
    showDialog(context: ctx, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(children: [
        const Icon(Icons.verified, color: Color(0xFF1E8B5A)), const SizedBox(width: 8),
        const Text('تم التحقق بنجاح', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _R('License ID', '${result.licenseId}'),
        _R('الحالة', result.status),
        _R('البريد', result.email),
        _R('يبدأ في', result.startsAt),
        _R('ينتهي في', result.expiresAt),
      ]),
      actions: [ElevatedButton(
        onPressed: () { Navigator.pop(ctx); ctx.read<ActivationCubit>().loadLicenses(); },
        style: ElevatedButton.styleFrom(backgroundColor: AppBrandColors.success, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        child: const Text('عرض التراخيص', style: TextStyle(color: Colors.white)),
      )],
    ));
  }

  Widget _R(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Text('$label: ', style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary)),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppBrandColors.textPrimary))),
    ]),
  );

  String _durationLabel(String dt) {
    const m = {'fourteen_days': '14 يوماً (تجريبي)', 'one_year': 'سنة', 'two_years': 'سنتان', 'three_years': '3 سنوات', 'lifetime': 'مدى الحياة', 'renewal': 'تجديد'};
    return m[dt] ?? dt;
  }
}

// ── Action buttons panel ──────────────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  final ActivationCubit cubit;
  const _ActionButtons({required this.cubit});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _btn(context, icon: Icons.key_outlined,      label: 'توليد رمز',    color: AppBrandColors.primary,    onTap: () => _showGenerateDialog(context)),
      const SizedBox(width: 8),
      _btn(context, icon: Icons.send_outlined,     label: 'إرسال الرمز', color: AppBrandColors.iceBlueDark, onTap: () => _showSendDialog(context)),
      const SizedBox(width: 8),
      _btn(context, icon: Icons.verified_outlined, label: 'التحقق',       color: AppBrandColors.success,    onTap: () => _showVerifyDialog(context)),
      const SizedBox(width: 8),
      _btn(context, icon: Icons.autorenew,         label: 'تجديد',        color: AppBrandColors.warning,    onTap: () => _showRenewalDialog(context)),
    ]);
  }

  Widget _btn(BuildContext ctx, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.3))),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }

  void _showGenerateDialog(BuildContext ctx) => showDialog(context: ctx, builder: (_) => BlocProvider.value(value: cubit, child: const _GenerateDialog(isRenewal: false)));
  void _showRenewalDialog(BuildContext ctx)  => showDialog(context: ctx, builder: (_) => BlocProvider.value(value: cubit, child: const _GenerateDialog(isRenewal: true)));
  void _showSendDialog(BuildContext ctx)     => showDialog(context: ctx, builder: (_) => BlocProvider.value(value: cubit, child: const _SendTokenDialog()));
  void _showVerifyDialog(BuildContext ctx)   => showDialog(context: ctx, builder: (_) => BlocProvider.value(value: cubit, child: const _VerifyTokenDialog()));
}

// ── Requests tab ──────────────────────────────────────────────────────────────

class _RequestsTab extends StatelessWidget {
  final List<LicenseRequest> requests;
  final Map<String, dynamic> meta;
  const _RequestsTab({required this.requests, required this.meta});

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) return const EmptyState(message: 'لا توجد طلبات تراخيص', icon: Icons.list_alt_outlined);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Header
          _tableHeader(),
          // Rows
          Expanded(child: ListView.separated(
            itemCount: requests.length,
            separatorBuilder: (_, __) => Divider(height: 1, color: AppBrandColors.border),
            itemBuilder: (ctx, i) => _RequestRow(request: requests[i]),
          )),
          // Pagination
          if ((meta['last_page'] as int? ?? 1) > 1) _pager(context, meta),
        ],
      ),
    );
  }

  Widget _tableHeader() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    decoration: BoxDecoration(
      color: AppBrandColors.surface,
      border: Border(bottom: BorderSide(color: AppBrandColors.border)),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
    ),
    child: Row(children: [
      Expanded(flex: 2, child: _th('الشركة')),
      Expanded(flex: 2, child: _th('المالك')),
      Expanded(flex: 3, child: _th('البريد الإلكتروني')),
      Expanded(flex: 1, child: _th('حالة الطلب')),
      Expanded(flex: 2, child: _th('آخر ترخيص')),
    ]),
  );

  Widget _th(String t) => Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppBrandColors.textSecondary, letterSpacing: 0.3));

  Widget _pager(BuildContext ctx, Map<String, dynamic> meta) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    decoration: BoxDecoration(border: Border(top: BorderSide(color: AppBrandColors.border))),
    child: Row(children: [
      Text('${meta['current_page']} / ${meta['last_page']}  (${meta['total']} طلب)', style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary)),
      const Spacer(),
      IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => ctx.read<ActivationCubit>().loadRequests(page: (meta['current_page'] as int) - 1)),
      IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => ctx.read<ActivationCubit>().loadRequests(page: (meta['current_page'] as int) + 1)),
    ]),
  );
}

class _RequestRow extends StatelessWidget {
  final LicenseRequest request;
  const _RequestRow({required this.request});

  @override
  Widget build(BuildContext context) {
    final ll = request.latestLicense;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        Expanded(flex: 2, child: Text(request.companyName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppBrandColors.textPrimary), overflow: TextOverflow.ellipsis)),
        Expanded(flex: 2, child: Text(request.ownerName, style: const TextStyle(fontSize: 13, color: AppBrandColors.textPrimary), overflow: TextOverflow.ellipsis)),
        Expanded(flex: 3, child: Text(request.email, style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary), overflow: TextOverflow.ellipsis)),
        Expanded(flex: 1, child: StatusBadge.fromStatus(request.status)),
        Expanded(flex: 2, child: ll == null
            ? const Text('—', style: TextStyle(fontSize: 12, color: AppBrandColors.textHint))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                StatusBadge.fromStatus(ll.status),
                const SizedBox(height: 4),
                Text(_durationLabel(ll.durationType), style: const TextStyle(fontSize: 11, color: AppBrandColors.textSecondary)),
              ])),
      ]),
    );
  }

  String _durationLabel(String dt) {
    const m = {'fourteen_days': '14 يوماً', 'one_year': 'سنة', 'two_years': 'سنتان', 'three_years': '3 سنوات', 'lifetime': 'مدى الحياة'};
    return m[dt] ?? dt;
  }
}

// ── Licenses tab ──────────────────────────────────────────────────────────────

class _LicensesTab extends StatelessWidget {
  final List<LicenseModel>   licenses;
  final Map<String, dynamic> meta;
  const _LicensesTab({required this.licenses, required this.meta});

  @override
  Widget build(BuildContext context) {
    if (licenses.isEmpty) return const EmptyState(message: 'لا توجد تراخيص', icon: Icons.verified_user_outlined);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _header(),
          Expanded(child: ListView.separated(
            itemCount: licenses.length,
            separatorBuilder: (_, __) => Divider(height: 1, color: AppBrandColors.border),
            itemBuilder: (ctx, i) => _LicenseRow(license: licenses[i]),
          )),
          if ((meta['last_page'] as int? ?? 1) > 1) _pager(context),
        ],
      ),
    );
  }

  Widget _header() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    decoration: BoxDecoration(
      color: AppBrandColors.surface,
      border: Border(bottom: BorderSide(color: AppBrandColors.border)),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
    ),
    child: Row(children: [
      Expanded(flex: 1, child: _th('ID')),
      Expanded(flex: 2, child: _th('المالك')),
      Expanded(flex: 2, child: _th('نوع المدة')),
      Expanded(flex: 1, child: _th('الحالة')),
      Expanded(flex: 2, child: _th('ينتهي في')),
      Expanded(flex: 2, child: _th('المولَّد بواسطة')),
    ]),
  );

  Widget _th(String t) => Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppBrandColors.textSecondary));

  Widget _pager(BuildContext ctx) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    decoration: BoxDecoration(border: Border(top: BorderSide(color: AppBrandColors.border))),
    child: Row(children: [
      Text('${meta['current_page']} / ${meta['last_page']}  (${meta['total']} ترخيص)', style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary)),
      const Spacer(),
      IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => ctx.read<ActivationCubit>().loadLicenses(page: (meta['current_page'] as int) - 1)),
      IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => ctx.read<ActivationCubit>().loadLicenses(page: (meta['current_page'] as int) + 1)),
    ]),
  );
}

class _LicenseRow extends StatelessWidget {
  final LicenseModel license;
  const _LicenseRow({required this.license});

  String _dur(String dt) {
    const m = {'fourteen_days': '14 يوماً', 'one_year': 'سنة', 'two_years': 'سنتان', 'three_years': '3 سنوات', 'lifetime': 'مدى الحياة'};
    return m[dt] ?? dt;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        Expanded(flex: 1, child: Text('#${license.id}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppBrandColors.primary))),
        Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(license.ownerName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppBrandColors.textPrimary), overflow: TextOverflow.ellipsis),
          Text(license.ownerEmail, style: const TextStyle(fontSize: 11, color: AppBrandColors.textSecondary), overflow: TextOverflow.ellipsis),
        ])),
        Expanded(flex: 2, child: Text(_dur(license.durationType), style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary))),
        Expanded(flex: 1, child: StatusBadge.fromStatus(license.status)),
        Expanded(flex: 2, child: Text(license.expiresAt ?? '—', style: const TextStyle(fontSize: 11, color: AppBrandColors.textSecondary))),
        Expanded(flex: 2, child: Text(license.generatedByName, style: const TextStyle(fontSize: 12, color: AppBrandColors.textSecondary), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}

// ── Dialogs ───────────────────────────────────────────────────────────────────

class _GenerateDialog extends StatefulWidget {
  final bool isRenewal;
  const _GenerateDialog({required this.isRenewal});
  @override State<_GenerateDialog> createState() => _GenerateDialogState();
}

class _GenerateDialogState extends State<_GenerateDialog> {
  final _formKey      = GlobalKey<FormState>();
  final _reqIdCtrl    = TextEditingController();
  final _installCtrl  = TextEditingController();
  final _genByCtrl    = TextEditingController();
  String _duration    = 'one_year';

  @override void dispose() { _reqIdCtrl.dispose(); _installCtrl.dispose(); _genByCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context);
    final args = (
      licenseRequestId:     int.parse(_reqIdCtrl.text),
      clientInstallationId: int.parse(_installCtrl.text),
      durationType:         _duration,
      generatedBy:          int.parse(_genByCtrl.text),
    );
    if (widget.isRenewal) {
      context.read<ActivationCubit>().generateRenewal(
        licenseRequestId: args.licenseRequestId,
        clientInstallationId: args.clientInstallationId,
        durationType: args.durationType,
        generatedBy: args.generatedBy,
      );
    } else {
      context.read<ActivationCubit>().generate(
        licenseRequestId: args.licenseRequestId,
        clientInstallationId: args.clientInstallationId,
        durationType: args.durationType,
        generatedBy: args.generatedBy,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Icon(widget.isRenewal ? Icons.autorenew : Icons.key_outlined, color: AppBrandColors.primary, size: 22),
                  const SizedBox(width: 10),
                  Text(widget.isRenewal ? 'تجديد الاشتراك' : 'توليد رمز التفعيل',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppBrandColors.textPrimary)),
                ]),
                const SizedBox(height: 20),
                AppTextField(controller: _reqIdCtrl, label: 'معرّف طلب الترخيص (license_request_id)', keyboardType: TextInputType.number,
                    validator: (v) => int.tryParse(v ?? '') == null ? 'رقم صحيح مطلوب' : null),
                const SizedBox(height: 14),
                AppTextField(controller: _installCtrl, label: 'معرّف التثبيت (client_installation_id)', keyboardType: TextInputType.number,
                    validator: (v) => int.tryParse(v ?? '') == null ? 'رقم صحيح مطلوب' : null),
                const SizedBox(height: 14),
                AppDropdown<String>(
                  value: _duration, label: 'نوع المدة',
                  items: const [
                    DropdownMenuItem(value: 'fourteen_days', child: Text('14 يوماً (تجريبي)')),
                    DropdownMenuItem(value: 'one_year',      child: Text('سنة')),
                    DropdownMenuItem(value: 'two_years',     child: Text('سنتان')),
                    DropdownMenuItem(value: 'three_years',   child: Text('3 سنوات')),
                    DropdownMenuItem(value: 'lifetime',      child: Text('مدى الحياة')),
                  ],
                  onChanged: (v) => setState(() => _duration = v!),
                ),
                const SizedBox(height: 14),
                AppTextField(controller: _genByCtrl, label: 'المولَّد بواسطة (Admin ID)', keyboardType: TextInputType.number,
                    validator: (v) => int.tryParse(v ?? '') == null ? 'رقم صحيح مطلوب' : null),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(child: AppButton(label: 'إلغاء', onPressed: () => Navigator.pop(context), outlined: true, color: AppBrandColors.textSecondary)),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton(
                    label: widget.isRenewal ? 'تجديد' : 'توليد الرمز',
                    onPressed: _submit,
                    icon: widget.isRenewal ? Icons.autorenew : Icons.key_outlined,
                    color: widget.isRenewal ? AppBrandColors.warning : null,
                  )),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Send Token Dialog ─────────────────────────────────────────────────────────

class _SendTokenDialog extends StatefulWidget {
  const _SendTokenDialog();
  @override State<_SendTokenDialog> createState() => _SendTokenDialogState();
}

class _SendTokenDialogState extends State<_SendTokenDialog> {
  final _formKey   = GlobalKey<FormState>();
  final _idCtrl    = TextEditingController();
  final _tokenCtrl = TextEditingController();

  @override void dispose() { _idCtrl.dispose(); _tokenCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context);
    context.read<ActivationCubit>().sendToken(
      licenseId:       int.parse(_idCtrl.text),
      activationToken: _tokenCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(children: [
                  Icon(Icons.send_outlined, color: AppBrandColors.iceBlueDark, size: 22),
                  SizedBox(width: 10),
                  Text('إرسال رمز التفعيل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppBrandColors.textPrimary)),
                ]),
                const SizedBox(height: 8),
                const Text('سيتم إرسال الرمز إلى بريد العميل المرتبط بالترخيص', style: TextStyle(fontSize: 12, color: AppBrandColors.textSecondary)),
                const SizedBox(height: 20),
                AppTextField(controller: _idCtrl, label: 'License ID', keyboardType: TextInputType.number,
                    prefixIcon: Icons.numbers, validator: (v) => int.tryParse(v ?? '') == null ? 'رقم صحيح مطلوب' : null),
                const SizedBox(height: 14),
                AppTextField(controller: _tokenCtrl, label: 'رمز التفعيل (activation_token)',
                    prefixIcon: Icons.vpn_key_outlined, validator: (v) => v == null || v.trim().isEmpty ? 'الرمز مطلوب' : null),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(child: AppButton(label: 'إلغاء', onPressed: () => Navigator.pop(context), outlined: true, color: AppBrandColors.textSecondary)),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton(label: 'إرسال', onPressed: _submit, icon: Icons.send_outlined, color: AppBrandColors.iceBlueDark)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Verify Token Dialog ───────────────────────────────────────────────────────

class _VerifyTokenDialog extends StatefulWidget {
  const _VerifyTokenDialog();
  @override State<_VerifyTokenDialog> createState() => _VerifyTokenDialogState();
}

class _VerifyTokenDialogState extends State<_VerifyTokenDialog> {
  final _formKey     = GlobalKey<FormState>();
  final _installCtrl = TextEditingController(); // client_installation_id
  final _emailCtrl   = TextEditingController();
  final _tokenCtrl   = TextEditingController();

  @override void dispose() { _installCtrl.dispose(); _emailCtrl.dispose(); _tokenCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context);
    context.read<ActivationCubit>().verifyToken(
      clientInstallationId: int.tryParse(_installCtrl.text.trim()) ?? 0,
      email:                _emailCtrl.text.trim(),
      activationToken:      _tokenCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(children: [
                  Icon(Icons.verified_outlined, color: AppBrandColors.success, size: 22),
                  SizedBox(width: 10),
                  Text('التحقق من رمز التفعيل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppBrandColors.textPrimary)),
                ]),
                const SizedBox(height: 8),
                const Text('بعد التحقق، يُفعَّل الترخيص ويبدأ العداد', style: TextStyle(fontSize: 12, color: AppBrandColors.textSecondary)),
                const SizedBox(height: 20),
                AppTextField(controller: _installCtrl, label: 'رقم التثبيت (client_installation_id)',
                    keyboardType: TextInputType.number, prefixIcon: Icons.computer_outlined,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'الرقم مطلوب';
                      if (int.tryParse(v.trim()) == null) return 'يجب أن يكون رقماً';
                      return null;
                    }),
                const SizedBox(height: 14),
                AppTextField(controller: _emailCtrl, label: 'بريد العميل (email)', keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined, validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'البريد مطلوب';
                      if (!v.contains('@')) return 'بريد غير صالح';
                      return null;
                    }),
                const SizedBox(height: 14),
                AppTextField(controller: _tokenCtrl, label: 'رمز التفعيل (activation_token)',
                    prefixIcon: Icons.vpn_key_outlined, validator: (v) => v == null || v.trim().isEmpty ? 'الرمز مطلوب' : null),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(child: AppButton(label: 'إلغاء', onPressed: () => Navigator.pop(context), outlined: true, color: AppBrandColors.textSecondary)),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton(label: 'تحقق', onPressed: _submit, icon: Icons.verified_outlined, color: AppBrandColors.success)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Token Result Dialog (generic) ─────────────────────────────────────────────

class _TokenResultDialog extends StatelessWidget {
  final String        title;
  final IconData      icon;
  final Color         iconColor;
  final List<Widget>  rows;
  final String        tokenValue;

  const _TokenResultDialog({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.rows,
    required this.tokenValue,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(children: [
        Icon(icon, color: iconColor),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...rows,
          const SizedBox(height: 12),
          const Text('رمز التفعيل:', style: TextStyle(fontSize: 12, color: AppBrandColors.textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF0F1F3), borderRadius: BorderRadius.circular(8)),
            child: Row(children: [
              Expanded(child: SelectableText(tokenValue, style: const TextStyle(fontSize: 14, fontFamily: 'monospace', fontWeight: FontWeight.w700, color: AppBrandColors.primary))),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                tooltip: 'نسخ الرمز',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: tokenValue));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رمز التفعيل ✓'), behavior: SnackBarBehavior.floating));
                },
              ),
            ]),
          ),
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: iconColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          child: const Text('حسناً', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

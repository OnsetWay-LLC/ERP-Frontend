// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp_system/constitem/const_colors.dart';
import 'package:erp_system/core/widgets/app_widgets.dart';
import 'package:erp_system/features/license_logs/cubit/license_log_cubit.dart';
import 'package:erp_system/features/license_logs/cubit/license_log_state.dart';
import 'package:erp_system/features/license_logs/data/license_log_repository.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';

class LicenseLogsScreen extends StatefulWidget {
  const LicenseLogsScreen({super.key});
  @override State<LicenseLogsScreen> createState() => _LicenseLogsScreenState();
}

class _LicenseLogsScreenState extends State<LicenseLogsScreen> {
  String? _actionFilter;

  static const _actions = [
    (value: null,         label: 'الكل'),
    (value: 'generated',  label: 'توليد'),
    (value: 'sent',       label: 'إرسال'),
    (value: 'verified',   label: 'تحقق'),
  ];

  @override
  void initState() {
    super.initState();
    context.read<LicenseLogCubit>().load();
  }

  void _applyFilter(String? action) {
    setState(() => _actionFilter = action);
    context.read<LicenseLogCubit>().load(action: action);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LicenseLogCubit, LicenseLogState>(
      builder: (ctx, state) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ────────────────────────────────────────────────────
              Row(children: [
                const Icon(Icons.history_outlined, color: AppColors.primary, size: 24),
                const SizedBox(width: AppSpacing.xs),
                const Expanded(child: Text('سجل التراخيص', style: TextStyle(fontSize: AppTypography.headingMd, fontWeight: AppTypography.bold, color: AppColors.primary))),
                IconButton(icon: const Icon(Icons.refresh), tooltip: 'تحديث', onPressed: () => ctx.read<LicenseLogCubit>().refresh()),
              ]),
              const SizedBox(height: AppSpacing.lg),

              // ── Action filter chips ────────────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: _actions.map((a) => Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.xs),
                  child: FilterChip(
                    label: Text(a.label),
                    selected: _actionFilter == a.value,
                    onSelected: (_) => _applyFilter(a.value),
                    selectedColor: AppColors.primary.withOpacity(0.15),
                    checkmarkColor: AppColors.primary,
                  ),
                )).toList()),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Content ───────────────────────────────────────────────────
              Expanded(child: _buildBody(ctx, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext ctx, LicenseLogState state) {
    if (state is LicenseLogLoading) return const Center(child: CircularProgressIndicator());
    if (state is LicenseLogError)   return Center(child: Text(state.message, style: const TextStyle(color: AppColors.error)));

    if (state is LicenseLogLoaded) {
      if (state.items.isEmpty) return const Center(child: Text('لا توجد سجلات', style: TextStyle(color: AppColors.textSecondary)));
      return Column(children: [
        Expanded(child: ListView.separated(
          itemCount: state.items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) => _LogTile(log: state.items[i]),
        )),
        const SizedBox(height: AppSpacing.md),
        _PaginationBar(meta: state.meta, onPage: (p) => ctx.read<LicenseLogCubit>().load(page: p, action: state.actionFilter)),
      ]);
    }

    return const SizedBox.shrink();
  }
}

// =============================================================================
// Log Tile
// =============================================================================

class _LogTile extends StatelessWidget {
  final LicenseLog log;
  const _LogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final actionInfo = _actionInfo(log.action);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: AppCard(child: Row(children: [
        // Action icon badge
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: actionInfo.color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(actionInfo.icon, color: actionInfo.color, size: 22),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(log.actionLabel, style: TextStyle(fontWeight: AppTypography.semiBold, color: actionInfo.color, fontSize: AppTypography.bodySm)),
            const Spacer(),
            Text(log.createdAt.substring(0, 16), style: const TextStyle(color: AppColors.textSecondary, fontSize: AppTypography.labelXs)),
          ]),
          const SizedBox(height: 2),
          Text(log.note, style: const TextStyle(color: AppColors.textPrimary, fontSize: AppTypography.bodySm)),
          if (log.license != null) ...[
            const SizedBox(height: 4),
            _InfoRow(label: 'رقم الترخيص', value: '#${log.licenseId} — ${log.license!.licenseType} — ${_statusAr(log.license!.status)}'),
          ],
          if (log.installation != null) ...[
            const SizedBox(height: 2),
            _InfoRow(label: 'الجهاز', value: '${log.installation!.deviceName} (${log.installation!.installationCode})'),
          ],
          if (log.creator?.name != null && log.creator!.name.isNotEmpty) ...[
            const SizedBox(height: 2),
            _InfoRow(label: 'بواسطة', value: log.creator!.name),
          ],
        ])),
      ]))
    );

  }

  ({IconData icon, Color color}) _actionInfo(String action) => switch (action) {
    'generated' => (icon: Icons.vpn_key_outlined,        color: AppColors.warning),
    'sent'      => (icon: Icons.send_outlined,           color: AppColors.primary),
    'verified'  => (icon: Icons.verified_user_outlined,  color: AppColors.success),
    _           => (icon: Icons.info_outline,            color: AppColors.textSecondary),
  };

  String _statusAr(String s) => switch (s) {
    'generated' => 'مولَّد',
    'active'    => 'نشط',
    'expired'   => 'منتهي',
    _           => s,
  };
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Row(children: [
    Text('$label: ', style: const TextStyle(color: AppColors.textSecondary, fontSize: AppTypography.labelXs)),
    Expanded(child: Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: AppTypography.labelXs), overflow: TextOverflow.ellipsis)),
  ]);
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

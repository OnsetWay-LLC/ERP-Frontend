import 'package:erp_system/features/client_requests/ui/client_requests_screen.dart';
import 'package:erp_system/features/license_logs/ui/license_logs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Ensure these imports point to your actual project paths
import 'package:erp_system/constitem/const_colors.dart';
import 'package:erp_system/core/widgets/app_widgets.dart';
import 'package:erp_system/features/auth/cubit/auth_cubit.dart';
import 'package:erp_system/features/auth/cubit/auth_state.dart';
import 'package:erp_system/features/admins/ui/admins_screen.dart';
import 'package:erp_system/features/activation/ui/activation_screen.dart';
import 'package:erp_system/features/setup/ui/setup_screen.dart';

enum _NavItem { admins, clients, activation, setup, logs }

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});
  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  _NavItem _current = _NavItem.clients;

  static const _items = [
    _SideItem(key: _NavItem.admins,     icon: Icons.manage_accounts_outlined,  label: 'المشرفون'),
    _SideItem(key: _NavItem.clients,    icon: Icons.people_alt_outlined,        label: 'طلبات العملاء'),
    _SideItem(key: _NavItem.activation, icon: Icons.verified_user_outlined,     label: 'التفعيل والتراخيص'),
    _SideItem(key: _NavItem.setup,      icon: Icons.settings_outlined,          label: 'إعداد التثبيت'),
    _SideItem(key: _NavItem.logs,       icon: Icons.history_outlined,           label: 'سجل التراخيص'),
  ];

  Widget _buildPage() {
    return switch (_current) {
      _NavItem.admins     => const AdminsScreen(),
      _NavItem.clients    => const ClientRequestsScreen(),
      _NavItem.activation => const ActivationScreen(),
      _NavItem.setup      => const SetupScreen(),
      _NavItem.logs       => const LicenseLogsScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    return Scaffold(
      backgroundColor: AppBrandColors.surface,
      appBar: wide ? null : _buildAppBar(context),
      drawer: wide ? null : _buildDrawer(context),
      body: wide
          ? Row(children: [
              _buildSidebar(context),
              Expanded(child: _buildPage()),
            ])
          : _buildPage(),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppBrandColors.primary,
      foregroundColor: Colors.white,
      title: const Text('OnsetWay Dashboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_outlined),
          tooltip: 'تسجيل الخروج',
          onPressed: () => _confirmLogout(context),
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(backgroundColor: AppBrandColors.sidebarBg, child: _sidebarContent(context));
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(width: 240, color: AppBrandColors.sidebarBg, child: _sidebarContent(context));
  }

  Widget _sidebarContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Logo area
        Container(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.hub_outlined, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('OnsetWay', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                  Text('Smart ERP', style: TextStyle(color: Color(0xFFCCDFF0), fontSize: 11)),
                ]),
              ]),
              const SizedBox(height: 20),
              BlocBuilder<AuthCubit, AuthState>(builder: (_, state) {
                if (state is AuthSuccess) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(children: [
                      CircleAvatar(radius: 16, backgroundColor: Colors.white.withOpacity(0.20),
                          child: Text(state.admin.name.isNotEmpty ? state.admin.name[0].toUpperCase() : 'A',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(state.admin.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                        Text(state.admin.roleLabel, style: const TextStyle(color: Color(0xFFCCDFF0), fontSize: 11)),
                      ])),
                    ]),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),

        // Nav items
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 12, bottom: 8),
                child: Text('القائمة الرئيسية', style: TextStyle(color: Color(0xFF7BBDE8), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
              ),
              ..._items.map((item) => _NavTile(
                item: item,
                selected: _current == item.key,
                onTap: () {
                  setState(() => _current = item.key);
                  if (MediaQuery.of(context).size.width < 900) Navigator.pop(context);
                },
              )),
            ],
          ),
        ),

        // Logout
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout_outlined, color: Color(0xFFCCDFF0), size: 18),
            label: const Text('تسجيل الخروج', style: TextStyle(color: Color(0xFFCCDFF0), fontSize: 13)),
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context, title: 'تسجيل الخروج',
      message: 'هل أنت متأكد من تسجيل الخروج؟', confirmLabel: 'خروج',
    );
    if (confirmed && context.mounted) context.read<AuthCubit>().logout();
  }
}

class _SideItem {
  final _NavItem   key;
  final IconData   icon;
  final String     label;
  const _SideItem({required this.key, required this.icon, required this.label});
}

class _NavTile extends StatelessWidget {
  final _SideItem    item;
  final bool         selected;
  final VoidCallback onTap;
  const _NavTile({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: selected ? Colors.white.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? Colors.white.withOpacity(0.25) : Colors.transparent),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(item.icon, color: selected ? Colors.white : const Color(0xFFCCDFF0), size: 20),
        title: Text(item.label, style: TextStyle(
          color: selected ? Colors.white : const Color(0xFFCCDFF0),
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        )),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
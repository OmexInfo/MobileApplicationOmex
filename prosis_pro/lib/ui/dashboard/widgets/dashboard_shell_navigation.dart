import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/core/user_display_prefs.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/theme/app_theme.dart';

class DashboardNavMenuItem {
  final Widget icon;
  final String title;
  final String route;

  const DashboardNavMenuItem({
    required this.icon,
    required this.title,
    required this.route,
  });
}

typedef _ProfileBuilder =
    Widget Function(BuildContext context, Map<String, dynamic>? profile);

/// Loads [UserDisplayPrefs] first (no spinner), then refreshes via [fetchProfile].
class _DashboardProfileBinder extends StatefulWidget {
  final _ProfileBuilder builder;

  const _DashboardProfileBinder({required this.builder});

  @override
  State<_DashboardProfileBinder> createState() =>
      _DashboardProfileBinderState();
}

class _DashboardProfileBinderState extends State<_DashboardProfileBinder> {
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final fromPrefs = await UserDisplayPrefs.readAsProfileMap();
    if (mounted && fromPrefs != null) {
      setState(() => _profile = fromPrefs);
    }
    try {
      final fresh = await AppServices.authRepository.fetchProfile();
      if (!mounted) return;
      if (fresh != null) {
        setState(() => _profile = fresh);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _profile);
  }
}

class DashboardPersistentSidebar extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final List<DashboardNavMenuItem> items;
  final int selectedIndex;
  final void Function(DashboardNavMenuItem item, int index) onItemTap;
  final VoidCallback onLogout;

  const DashboardPersistentSidebar({
    super.key,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.items,
    required this.selectedIndex,
    required this.onItemTap,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.paddingOf(context).top;
    final double appBarHeight = kToolbarHeight + statusBarHeight + 12;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      width: isExpanded ? 280 : 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Container(
        color: AppTheme.primaryBlue,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: appBarHeight,
              decoration: const BoxDecoration(color: AppTheme.primaryBlue),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isExpanded ? 20 : 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onToggleExpanded,
                          borderRadius: BorderRadius.circular(5),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Icon(
                              isExpanded ? Icons.menu_open : Icons.menu,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              padding: EdgeInsets.fromLTRB(
                isExpanded ? 24 : 16,
                24,
                isExpanded ? 24 : 16,
                24,
              ),
              child: Column(
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                    child: isExpanded
                        ? _DashboardProfileBinder(
                            builder: (context, profile) {
                              final initials = _profileInitials(profile);
                              final name = _profileDisplayName(profile);
                              final email = _profileEmail(profile);
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.2,
                                          ),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 40,
                                      backgroundColor: Colors.white,
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 600,
                                        ),
                                        curve: Curves.easeInOut,
                                        style: const TextStyle(
                                          color: AppTheme.primaryBlue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 28,
                                        ),
                                        child: Text(initials),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  AnimatedOpacity(
                                    duration: const Duration(milliseconds: 500),
                                    opacity: isExpanded ? 1.0 : 0.0,
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  AnimatedOpacity(
                                    duration: const Duration(milliseconds: 500),
                                    opacity: isExpanded ? 1.0 : 0.0,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        FaIcon(
                                          FontAwesomeIcons.envelope,
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                          size: 16,
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            email,
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.85,
                                              ),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                color: Colors.white,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = selectedIndex == index;
                    return _SidebarMenuTile(
                      item: item,
                      isSelected: isSelected,
                      isExpanded: isExpanded,
                      onTap: () => onItemTap(item, index),
                    );
                  },
                ),
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _SidebarLogoutButton(
                    isExpanded: isExpanded,
                    onLogout: onLogout,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarMenuTile extends StatelessWidget {
  final DashboardNavMenuItem item;
  final bool isSelected;
  final bool isExpanded;
  final VoidCallback onTap;

  const _SidebarMenuTile({
    required this.item,
    required this.isSelected,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            padding: EdgeInsets.symmetric(
              horizontal: isExpanded ? 12 : 8,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: isSelected
                  ? Border.all(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                      width: 1.5,
                    )
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.blue.withValues(alpha: 0.15)
                        : Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: IconTheme(
                    data: IconThemeData(
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : Colors.grey[600],
                      size: 20,
                    ),
                    child: item.icon,
                  ),
                ),
                if (isExpanded)
                  Expanded(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 500),
                      opacity: isExpanded ? 1.0 : 0.0,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  color: isSelected
                                      ? AppTheme.primaryBlue
                                      : Colors.grey[800],
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  fontSize: 15,
                                  letterSpacing: 0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // if (isSelected)
                            //   const Padding(
                            //     padding: EdgeInsets.only(left: 8),
                            //     child: FaIcon(
                            //       FontAwesomeIcons.check,
                            //       color: AppTheme.primaryBlue,
                            //       size: 20,
                            //     ),
                            //   ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarLogoutButton extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onLogout;

  const _SidebarLogoutButton({
    required this.isExpanded,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onLogout,
        borderRadius: BorderRadius.circular(5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(
            horizontal: isExpanded ? 12 : 8,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: Colors.red.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: isExpanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FaIcon(
                  FontAwesomeIcons.arrowRightFromBracket,
                  color: Colors.red,
                  size: 20,
                ),
              ),
              if (isExpanded)
                Expanded(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: isExpanded ? 1.0 : 0.0,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        appText(context, 'Logout'),
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          letterSpacing: 0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardMobileDrawer extends StatelessWidget {
  final List<DashboardNavMenuItem> items;
  final int selectedIndex;
  final void Function(DashboardNavMenuItem item, int index) onItemTap;
  final VoidCallback onLogout;

  const DashboardMobileDrawer({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemTap,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(5),
          bottomRight: Radius.circular(5),
        ),
      ),
      child: Container(
        color: const Color(0xFFFAFAFA),
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1976D2), AppTheme.primaryBlue],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(5),
                  bottomRight: Radius.circular(5),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
              child: _DashboardProfileBinder(
                builder: (context, profile) {
                  final initials = _profileInitials(profile);
                  final name = _profileDisplayName(profile);
                  final email = _profileEmail(profile);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          FaIcon(
                            FontAwesomeIcons.envelope,
                            color: Colors.white.withValues(alpha: 0.8),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              email,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isSelected = selectedIndex == index;
                  return _DrawerMenuTile(
                    item: item,
                    isSelected: isSelected,
                    onSelected: () => onItemTap(item, index),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _DrawerLogoutButton(onLogout: onLogout),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerMenuTile extends StatelessWidget {
  final DashboardNavMenuItem item;
  final bool isSelected;
  final VoidCallback onSelected;

  const _DrawerMenuTile({
    required this.item,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            onSelected();
          },
          borderRadius: BorderRadius.circular(5),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: isSelected
                  ? Border.all(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                      width: 1.5,
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.blue.withValues(alpha: 0.15)
                        : Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: IconTheme(
                    data: IconThemeData(
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : Colors.grey[600],
                      size: 20,
                    ),
                    child: item.icon, // 👈 render directly
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : Colors.grey[800],
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontSize: 15,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                // if (isSelected)
                //   const FaIcon(
                //     FontAwesomeIcons.check,
                //     color: AppTheme.primaryBlue,
                //     size: 20,
                //   ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerLogoutButton extends StatelessWidget {
  final VoidCallback onLogout;

  const _DrawerLogoutButton({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onLogout,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: Colors.red.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: FaIcon(
                  FontAwesomeIcons.arrowRightFromBracket,
                  color: Colors.red,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                appText(context, 'Logout'),
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _profileDisplayName(Map<String, dynamic>? profile) {
  final firstName = _profileField(profile, 'firstName');
  final lastName = _profileField(profile, 'lastName');
  final userName = _profileField(profile, 'userName');
  final fullName = [firstName, lastName].where((v) => v.isNotEmpty).join(' ');
  if (fullName.isNotEmpty) return fullName;
  if (userName.isNotEmpty) return userName;
  return 'User';
}

String _profileEmail(Map<String, dynamic>? profile) {
  final email = _profileField(profile, 'email');
  if (email.isNotEmpty) return email;
  final userName = _profileField(profile, 'userName');
  if (userName.isNotEmpty) return userName;
  return '—';
}

String _profileInitials(Map<String, dynamic>? profile) {
  final firstName = _profileField(profile, 'firstName');
  final lastName = _profileField(profile, 'lastName');
  final fullName = [firstName, lastName].where((v) => v.isNotEmpty).join(' ');
  if (fullName.isNotEmpty) {
    final parts = fullName.split(' ').where((p) => p.isNotEmpty).toList();
    final first = parts.isNotEmpty ? parts.first[0] : '';
    final second = parts.length > 1 ? parts[1][0] : '';
    final initials = '$first$second'.trim();
    if (initials.isNotEmpty) return initials.toUpperCase();
  }
  final userName = _profileField(profile, 'userName');
  if (userName.isNotEmpty) {
    return userName.substring(0, 1).toUpperCase();
  }
  return 'U';
}

String _profileField(Map<String, dynamic>? profile, String key) {
  if (profile == null) return '';
  final value = profile[key];
  if (value == null) return '';
  return value.toString().trim();
}

void openDashboardRoute(BuildContext context, DashboardNavMenuItem item) {
  if (item.route != AppRoutes.dashboard) {
    Navigator.pushNamed(context, item.route);
  }
}

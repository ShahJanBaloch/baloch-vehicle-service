import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DashboardNavItem {
  const DashboardNavItem({
    required this.label,
    required this.path,
    required this.icon,
  });

  final String label;
  final String path;
  final IconData icon;
}

class DashboardLayout extends StatelessWidget {
  const DashboardLayout({
    super.key,
    required this.title,
    required this.userName,
    required this.currentPath,
    required this.items,
    required this.onSignOut,
    required this.child,
    this.admin = false,
  });

  final String title;
  final String userName;
  final String currentPath;
  final List<DashboardNavItem> items;
  final VoidCallback onSignOut;
  final Widget child;
  final bool admin;

  static const _navy = Color(0xFF142B45);

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;
    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        body: SafeArea(
          child: Row(
            children: [
              SizedBox(
                width: 256,
                child: _Sidebar(
                  userName: userName,
                  items: items,
                  currentPath: currentPath,
                  onSignOut: onSignOut,
                  admin: admin,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(
                      title: title,
                      userName: userName,
                      onSignOut: onSignOut,
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(title),
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Open navigation menu',
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: const Color(0xFFE7F4F3),
              child: Text(
                _initials(userName),
                style: const TextStyle(
                  color: _navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: _Sidebar(
          userName: userName,
          items: items,
          currentPath: currentPath,
          onSignOut: onSignOut,
          admin: admin,
          dismissOnSelect: true,
        ),
      ),
      body: child,
    );
  }

  static String _initials(String value) {
    final words = value.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.first.isEmpty) return 'BV';
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.userName,
    required this.items,
    required this.currentPath,
    required this.onSignOut,
    required this.admin,
    this.dismissOnSelect = false,
  });

  final String userName;
  final List<DashboardNavItem> items;
  final String currentPath;
  final VoidCallback onSignOut;
  final bool admin;
  final bool dismissOnSelect;

  static const _navy = Color(0xFF142B45);
  static const _teal = Color(0xFF13A89E);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 18, 30),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.car_repair_rounded,
                    color: _teal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Text(
                    'BALOCH\nVEHICLE SERVICE',
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.3,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              admin ? 'MANAGEMENT' : 'YOUR GARAGE',
              style: TextStyle(
                color: Colors.white.withValues(alpha: .46),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (final item in items)
            _NavigationEntry(
              item: item,
              selected: item.path == currentPath,
              dismissOnSelect: dismissOnSelect,
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.white.withValues(alpha: .12),
                  child: Text(
                    DashboardLayout._initials(userName),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
            child: TextButton.icon(
              onPressed: onSignOut,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Align(
                alignment: Alignment.centerLeft,
                child: Text('Sign out'),
              ),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withValues(alpha: .76),
                minimumSize: const Size.fromHeight(44),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationEntry extends StatelessWidget {
  const _NavigationEntry({
    required this.item,
    required this.selected,
    required this.dismissOnSelect,
  });

  final DashboardNavItem item;
  final bool selected;
  final bool dismissOnSelect;

  static const _teal = Color(0xFF13A89E);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color:
            selected ? Colors.white.withValues(alpha: .10) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            if (dismissOnSelect) Navigator.of(context).pop();
            context.go(item.path);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 19,
                  color: selected ? _teal : Colors.white.withValues(alpha: .68),
                ),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : Colors.white.withValues(alpha: .76),
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.userName,
    required this.onSignOut,
  });

  final String title;
  final String userName;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5EAF0))),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF142B45),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const Spacer(),
          Text(
            userName,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF718096),
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFE7F4F3),
            child: Text(
              DashboardLayout._initials(userName),
              style: const TextStyle(
                color: Color(0xFF142B45),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Sign out',
            onPressed: onSignOut,
            icon: const Icon(Icons.logout_rounded),
            color: const Color(0xFF718096),
          ),
        ],
      ),
    );
  }
}

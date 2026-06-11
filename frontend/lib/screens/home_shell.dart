import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/screens/knowledge_base_screen.dart';
import 'package:learny/screens/lesson_timeline_tab.dart';
import 'package:learny/screens/profile_screen.dart';
import 'package:learny/theme/app_colors.dart';
import 'package:learny/theme/system_ui_style.dart';
import 'package:learny/widgets/progress_ring.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  int _lessonTabSector = 1;
  double _lessonTabCompletionPercent = 0;

  static const _tabs = [
    _HomeTab(
      label: 'Lessons',
      icon: Icons.edit_outlined,
      selectedIcon: Icons.edit,
    ),
    _HomeTab(
      label: 'Knowledge Base',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
    ),
    _HomeTab(
      label: 'Your Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  void _onTabSelected(int index) {
    if (_selectedIndex == index) {
      return;
    }
    setState(() => _selectedIndex = index);
  }

  TextStyle? _appBarTitleStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium?.copyWith(
          color: kHeaderTextColor,
          fontSize: kAppBarTitleFontSize,
          fontWeight: FontWeight.w600,
        );
  }

  TextStyle? _sectorTitleStyle(BuildContext context) {
    return _appBarTitleStyle(context)?.copyWith(
          letterSpacing: kSectorTitleLetterSpacing,
        );
  }

  PreferredSizeWidget? _appBarForIndex(int index) {
    return switch (index) {
      0 => learnyAppBar(
          context,
          titleWidget: SizedBox(
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SECTOR $_lessonTabSector',
                  style: _sectorTitleStyle(context),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Completion:',
                      style: _appBarTitleStyle(context),
                    ),
                    const SizedBox(width: 8),
                    ProgressRing(
                      progress:
                          (_lessonTabCompletionPercent / 100).clamp(0.0, 1.0),
                    ),
                  ],
                ),
              ],
            ),
          ),
          showBackButton: false,
          centerTitle: false,
          titleHorizontalPadding: kLessonAppBarHorizontalPadding,
        ),
      1 => learnyAppBar(
          context,
          title: 'Knowledge Base',
          showBackButton: false,
        ),
      2 => learnyAppBar(
          context,
          title: 'Your Profile',
          showBackButton: false,
        ),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: kSystemUiOverlay,
      child: Scaffold(
        appBar: _appBarForIndex(_selectedIndex),
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            LessonTimelineTab(
              onSectorChanged: (sector) {
                if (_lessonTabSector != sector) {
                  setState(() => _lessonTabSector = sector);
                }
              },
              onCompletionChanged: (percent) {
                if (_lessonTabCompletionPercent != percent) {
                  setState(() => _lessonTabCompletionPercent = percent);
                }
              },
            ),
            const KnowledgeBaseScreen(),
            ProfileScreen(isActive: _selectedIndex == 2),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: _HomeBottomNavBar(
              selectedIndex: _selectedIndex,
              tabs: _tabs,
              onTabSelected: _onTabSelected,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeTab {
  const _HomeTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _HomeBottomNavBar extends StatelessWidget {
  const _HomeBottomNavBar({
    required this.selectedIndex,
    required this.tabs,
    required this.onTabSelected,
  });

  static const double _barHeight = 56;
  static const double _indicatorInsetH = 14;
  static const double _indicatorInsetV = 8;
  static const Duration _slideDuration = Duration(milliseconds: 280);

  final int selectedIndex;
  final List<_HomeTab> tabs;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _barHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / tabs.length;
          final indicatorWidth = tabWidth - _indicatorInsetH * 2;
          final indicatorLeft = tabWidth * selectedIndex + _indicatorInsetH;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: _slideDuration,
                curve: Curves.easeOutCubic,
                left: indicatorLeft,
                top: _indicatorInsetV,
                width: indicatorWidth,
                height: _barHeight - _indicatorInsetV * 2,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: kNavBarActiveBackground,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: _HomeNavButton(
                        tab: tabs[i],
                        selected: selectedIndex == i,
                        onTap: () => onTabSelected(i),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeNavButton extends StatelessWidget {
  const _HomeNavButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _HomeTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        label: tab.label,
        child: SizedBox(
          height: 56,
          child: Center(
            child: Icon(
              selected ? tab.selectedIcon : tab.icon,
              size: 28,
              color:
                  selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

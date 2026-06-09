import 'package:flutter/material.dart';
import 'package:learny/models/lesson.dart';
import 'package:learny/navigation/app_navigation.dart';
import 'package:learny/theme/app_colors.dart';

const double _kListHorizontalMargin = 16;
const double _kListVerticalGap = 8;
const double _kTileRadius = 12;
const Color _kTileBackground = Color(0xFFE3F2FD);

class KnowledgeBaseTypeScreen extends StatelessWidget {
  const KnowledgeBaseTypeScreen({
    super.key,
    required this.title,
    required this.entries,
  });

  final String title;
  final List<KnowledgeBaseLesson> entries;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: learnyAppBar(
        context,
        title: title,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: entries.isEmpty
          ? Center(
              child: Text(
                'There is nothing here yet',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: kHeaderTextColor.withValues(alpha: 0.7),
                    ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(_kListHorizontalMargin),
              itemCount: entries.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: _kListVerticalGap),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return _ExpandableRuleTile(
                  title: entry.lesson.header,
                  rule: entry.lesson.rule,
                );
              },
            ),
    );
  }
}

class _ExpandableRuleTile extends StatefulWidget {
  const _ExpandableRuleTile({
    required this.title,
    required this.rule,
  });

  final String title;
  final String rule;

  @override
  State<_ExpandableRuleTile> createState() => _ExpandableRuleTileState();
}

class _ExpandableRuleTileState extends State<_ExpandableRuleTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _kTileBackground,
        borderRadius: BorderRadius.circular(_kTileRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: kHeaderTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                    color: kTimelineBlue,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(
              height: 1,
              color: kTimelineBlue.withValues(alpha: 0.2),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Text(
                widget.rule,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: kHeaderTextColor,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

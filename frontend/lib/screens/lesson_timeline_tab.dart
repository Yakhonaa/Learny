import 'package:flutter/material.dart';

import 'package:learny/config/api_config.dart';

import 'package:learny/models/lesson.dart';

import 'package:learny/services/lesson_api.dart';

import 'package:learny/services/test_score_store.dart';

import 'package:learny/widgets/multi_sector_timeline.dart';



class LessonTimelineTab extends StatefulWidget {

  const LessonTimelineTab({

    super.key,

    this.onSectorChanged,

    this.onCompletionChanged,

  });



  final ValueChanged<int>? onSectorChanged;

  final ValueChanged<double>? onCompletionChanged;



  @override

  State<LessonTimelineTab> createState() => _LessonTimelineTabState();

}



class _LessonTimelineTabState extends State<LessonTimelineTab> {

  AllLessonsResponse? _lessons;

  Map<String, double> _testProgress = {};

  bool _loading = true;

  String? _error;

  int _sectorIndex = 0;



  @override

  void initState() {

    super.initState();

    _loadAll();

  }



  Iterable<({int sector, int lesson})> _lessonKeys(AllLessonsResponse data) {

    return data.sectors.expand(

      (sector) => sector.lessons.map(

        (lesson) => (sector: sector.sector, lesson: lesson.lesson),

      ),

    );

  }



  Future<void> _loadAll() async {

    setState(() {

      _loading = true;

      _error = null;

    });



    try {

      final lessons =

          await LessonApi(baseUrl: ApiConfig.baseUrl).fetchAllLessons();

      final progress =

          await TestScoreStore.loadAllProgress(_lessonKeys(lessons));

      if (!mounted) {

        return;

      }

      setState(() {

        _lessons = lessons;

        _testProgress = progress;

        _loading = false;

        _sectorIndex = 0;

      });

      _notifyHeader();

    } catch (e) {

      if (!mounted) {

        return;

      }

      setState(() {

        _loading = false;

        _error = e.toString();

      });

    }

  }



  Future<void> _refreshProgress() async {

    final lessons = _lessons;

    if (lessons == null) {

      return;

    }



    final progress =

        await TestScoreStore.loadAllProgress(_lessonKeys(lessons));

    if (!mounted) {

      return;

    }

    setState(() => _testProgress = progress);

    _notifyHeader();

  }



  void _onSectorIndexChanged(int index) {

    if (_sectorIndex != index) {

      setState(() => _sectorIndex = index);

    }

    _notifyHeader();

  }



  void _notifyHeader() {

    final sector = _currentSector;

    if (sector == null) {

      return;

    }



    widget.onSectorChanged?.call(sector.sector);

    widget.onCompletionChanged?.call(

      computeSectorCompletionPercent(

        sector.sector,

        sector.lessons,

        _testProgress,

      ),

    );

  }



  SectorLessons? get _currentSector {

    final lessons = _lessons;

    if (lessons == null || lessons.sectors.isEmpty) {

      return null;

    }



    final index = _sectorIndex.clamp(0, lessons.sectors.length - 1);

    return lessons.sectors[index];

  }



  @override

  Widget build(BuildContext context) {

    if (_loading) {

      return const Center(child: CircularProgressIndicator());

    }



    if (_error != null) {

      return Center(

        child: Padding(

          padding: const EdgeInsets.all(24),

          child: Text(

            'Failed to load lessons.\n$_error',

            textAlign: TextAlign.center,

            style: TextStyle(color: Theme.of(context).colorScheme.error),

          ),

        ),

      );

    }



    final lessons = _lessons;

    if (lessons == null || lessons.sectors.isEmpty) {

      return const Center(child: Text('No lessons found.'));

    }



    return LayoutBuilder(

      builder: (context, constraints) {

        return MultiSectorTimeline(

          sectors: lessons.sectors,

          viewportWidth: constraints.maxWidth,

          viewportHeight: constraints.maxHeight,

          testProgress: _testProgress,

          onLessonOpened: _refreshProgress,

          onSectorIndexChanged: _onSectorIndexChanged,

        );

      },

    );

  }

}



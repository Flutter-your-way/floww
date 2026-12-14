import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';
import 'package:floww/core/yoga/data/yoga_module_data.dart';
import 'package:floww/core/yoga/models/yoga_course_view_data.dart';
import 'package:floww/core/yoga/models/yoga_library_guide.dart';
import 'package:floww/core/yoga/models/yoga_profile.dart';

class YogaLibraryPresenter {
  YogaLibraryPresenter._();

  static const List<LibraryGuideItem<YogaLibraryGuide>> guides = [
    LibraryGuideItem(
      value: YogaLibraryGuide.course,
      icon: AppIcons.yoga,
      title: 'Course & safety',
      subtitle: 'Learning goals, safety essentials and your 4-week path.',
    ),
    LibraryGuideItem(
      value: YogaLibraryGuide.surya,
      icon: AppIcons.sunlight,
      title: 'Surya Namaskar',
      subtitle: 'The gentle sun salutation, step by step.',
    ),
  ];

  static List<YogaTimelineItem> suryaStepsOf(YogaProfile profile) => [
    for (final step in YogaModuleData.suryaSteps)
      YogaTimelineItem(
        range: '${step.number}',
        title: step.isSkippedFor(profile.cautions)
            ? '${step.title} · skipped for you'
            : step.title,
        detail: step.instruction,
      ),
  ];
}

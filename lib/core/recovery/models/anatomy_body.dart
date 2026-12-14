import 'package:floww/config/constants/app_images.dart';

enum AnatomyBody {
  male(AppImages.anatomyModel),
  female(AppImages.anatomyFemaleModel);

  const AnatomyBody(this.asset);

  final String asset;

  static const String _female = 'Female';

  static AnatomyBody of(String? biologicalSex) =>
      biologicalSex == _female ? female : male;
}

import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/gym/services/gym_screening.dart';
import 'package:floww/core/workout/services/exercise_name_matcher.dart';
import 'package:floww/core/yoga/data/yoga_postures_data.dart';
import 'package:floww/core/yoga/models/yoga_caution.dart';

class JointSafety {
  const JointSafety._();

  static final Map<GymJoint, RegExp> _loading = {
    GymJoint.shoulder: RegExp(
      r'\bdips?\b|pike (push|press|hspu|hold)|downward dog|handstand|hspu|'
      r'overhead|shoulder press|push press|military|arnold|upright row|'
      r'pullover|planche|muscle-up|pulldown \(wide|wide-grip pull|ball slam|'
      r'dumbbell fly|snatch|jerk|thruster|german hang|inverted hang|'
      r'inverted tuck|back lever|human.flag|\bcrow\b|frogstand',
    ),
    GymJoint.elbow: RegExp(
      r'\bdips?\b|triceps extension|overhead.*extension|skull|\bchin',
    ),
    GymJoint.wrist: RegExp(
      r'handstand|hspu|planche|pseudo|\bcrow\b|frogstand|front squat',
    ),
    GymJoint.knee: RegExp(
      r'lunge|jump|pistol|step-up|shrimp|sissy|landing|\bhops?\b|cossack|'
      r'burpee|knee push-up|\(kneeling\)|stair or hill',
    ),
    GymJoint.lowerBack: RegExp(r'superman|\barch|good morning'),
    GymJoint.neck: RegExp('headstand|bridge hold'),
  };
  static const Set<String> _spared = {
    GymScreening.stepUp,
    GymScreening.reverseLunge,
  };
  static const Map<GymJoint, YogaCaution> _cautions = {
    GymJoint.shoulder: YogaCaution.shoulder,
    GymJoint.wrist: YogaCaution.wrist,
    GymJoint.knee: YogaCaution.knee,
    GymJoint.lowerBack: YogaCaution.back,
    GymJoint.neck: YogaCaution.neck,
  };
  static const Map<String, GymJoint> _joints = {
    'knee': GymJoint.knee,
    'elbow': GymJoint.elbow,
    'wrist': GymJoint.wrist,
    'neck': GymJoint.neck,
    'spine': GymJoint.lowerBack,
  };
  static const Map<String, GymJoint> _shared = {
    'shoulder': GymJoint.shoulder,
    'back': GymJoint.lowerBack,
  };
  static const String _shoulder = 'shoulder';
  static const Set<String> _painWords = {
    'pain',
    'painful',
    'injury',
    'injured',
    'hurt',
    'hurting',
    'bad',
    'sore',
    'soreness',
    'ache',
    'aching',
    'achy',
    'strain',
    'strained',
    'tweaked',
    'discomfort',
    'killing',
    'pinching',
    'clicking',
    'stiff',
    'swollen',
    'torn',
    'impingement',
    'issue',
    'problem',
    'friendly',
    'safe',
    'lower',
    'left',
    'right',
  };

  static Set<YogaCaution> cautionsOf(Set<GymJoint> joints) => {
    for (final joint in joints) ?_cautions[joint],
  };

  static bool loads(ExerciseCatalogEntry exercise, Set<GymJoint> joints) =>
      loadsNamed(exercise.id, exercise.name, joints);

  static bool loadsNamed(String id, String name, Set<GymJoint> joints) {
    if (joints.isEmpty) return false;
    final posture = YogaPosturesData.byId(id);
    if (posture != null) return posture.isCautionedFor(cautionsOf(joints));
    final gym = GymLibrary.exercise(id);
    if (gym != null) {
      final profile = GymProfile(painJoints: joints);
      if (gym.tags.any(GymScreening.heldTagsOf(profile).contains) ||
          GymScreening.swapOf(id, profile) != null) {
        return true;
      }
      if (_spared.contains(id)) return false;
    }
    final text = name.toLowerCase();
    return joints.any((joint) => _loading[joint]?.hasMatch(text) ?? false);
  }

  static Set<GymJoint> jointsIn(Iterable<String> terms) => {
    for (final term in terms) ..._jointsOf(term),
  };

  static bool isJoint(String term) => _jointsOf(term).isNotEmpty;

  static bool isOnlyJoint(String term) =>
      isJoint(term) && _coreOf(term).every(_isJointWord);

  static bool _isJointWord(String word) =>
      _joints.containsKey(word) || _shared.containsKey(word);

  static Set<String> _coreOf(String term) =>
      ExerciseNameMatcher.wordsOf(term).difference(_painWords);

  static Set<GymJoint> _jointsOf(String term) {
    final words = ExerciseNameMatcher.wordsOf(term);
    final isPainful = words.any(_painWords.contains);
    final isBare = _coreOf(term).every(_isJointWord);
    final isShoulder = term.trim().toLowerCase() == _shoulder;
    return {
      for (final word in words) ...{
        if (isPainful || isBare) ?_joints[word],
        if (isPainful || isShoulder) ?_shared[word],
      },
    };
  }
}

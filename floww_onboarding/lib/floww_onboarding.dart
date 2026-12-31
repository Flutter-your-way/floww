/// The FLOWW onboarding as one Flutter screen.
///
/// Call [FlowwOnboarding.warmUp] early, give [FlowwOnboarding] a
/// [FlowwOnboardingHandler] that talks to your own services, and wait for
/// [FlowwOnboardingHandler.onFinished].
library;

export 'src/handler.dart';
export 'src/models.dart';
export 'src/onboarding.dart' show FlowwOnboarding;

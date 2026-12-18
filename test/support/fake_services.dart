import 'dart:convert';
import 'dart:typed_data';

import 'package:floww/config/constants/app_subscription.dart';
import 'package:floww/config/entities/measurement_system.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/config/utils/share/share_service.dart';
import 'package:floww/core/premium/services/invoice_pdf_service.dart';
import 'package:floww/core/premium/services/invoice_preview_service.dart';
import 'package:floww/core/premium/models/store_offer.dart';
import 'package:floww/core/premium/services/premium_service.dart';
import 'package:floww/core/profile/models/profile_account.dart';
import 'package:floww/core/profile/models/profile_edit_data.dart';
import 'package:floww/core/profile/services/profile_service.dart';

const double testMonthlyPrice = 499;
const double testYearlyPrice = 3999;
const int testTrialDays = 7;

double testPriceFor(SubscriptionTerm term) => switch (term) {
  SubscriptionTerm.monthly => testMonthlyPrice,
  SubscriptionTerm.yearly => testYearlyPrice,
};

ProfileAccount buildAccount({
  String? name = 'Von Doe',
  String? email,
  double? heightCm = 178,
  double? weightKg = 76,
  String? biologicalSex,
  MeasurementSystem unitSystem = MeasurementSystem.metric,
  String? goal = 'Lose Fat',
  String? diet = 'Flexible',
  String? experience = 'Intermediate',
  String? trainingType = 'Gym',
  double? stepsTarget = 10000,
  double? sleepTargetHours = 8,
  double? waterTargetLiters = 2.5,
  DateTime? memberSince,
  SubscriptionEntity? subscription,
}) => ProfileAccount(
  name: name,
  email: email,
  heightCm: heightCm,
  weightKg: weightKg,
  biologicalSex: biologicalSex,
  unitSystem: unitSystem,
  goal: goal,
  diet: diet,
  experience: experience,
  trainingType: trainingType,
  stepsTarget: stepsTarget,
  sleepTargetHours: sleepTargetHours,
  waterTargetLiters: waterTargetLiters,
  memberSince: memberSince,
  subscription: subscription,
);

final DateTime _defaultStart = DateTime(DateTime.now().year - 1, 8, 12);
final DateTime _defaultRenewal = DateTime(DateTime.now().year + 1, 8, 12);

SubscriptionEntity buildSubscription({
  SubscriptionStatus status = SubscriptionStatus.active,
  SubscriptionTerm term = SubscriptionTerm.yearly,
  double price = testYearlyPrice,
  String periodLabel = '/year',
  String planLabel = 'Yearly Plan',
  DateTime? startedAt,
  DateTime? renewsOn,
  DateTime? trialEndsOn,
  String currency = '',
}) => SubscriptionEntity(
  uid: 'test-uid',
  status: status,
  term: term,
  price: price,
  periodLabel: periodLabel,
  planLabel: planLabel,
  startedAt: startedAt ?? _defaultStart,
  renewsOn: renewsOn ?? _defaultRenewal,
  isSimulated: true,
  updatedAt: startedAt ?? _defaultStart,
  planId: term.planId,
  trialEndsOn: trialEndsOn,
  currency: currency,
);

SubscriptionInvoiceEntity buildInvoice({
  required String id,
  double amount = testYearlyPrice,
  String planLabel = 'Yearly Plan',
  String planId = AppSubscription.yearlyPlanId,
  required DateTime paidAt,
}) => SubscriptionInvoiceEntity(
  id: id,
  amount: amount,
  planLabel: planLabel,
  paidAt: paidAt,
  isPaid: true,
  isSimulated: true,
  planId: planId,
);

class FakeProfileService extends ProfileService {
  FakeProfileService({ProfileAccount? account})
    : account = account ?? buildAccount();

  ProfileAccount account;
  PersonalInformationDraft? savedPersonalInformation;
  DailyTargetsDraft? savedDailyTargets;
  MeasurementSystem? savedMeasurementSystem;

  @override
  Stream<ProfileAccount> watchAccount() => Stream.value(account);

  @override
  Future<ProfileAccount> loadAccount() async => account;

  @override
  Future<void> savePersonalInformation(PersonalInformationDraft draft) async {
    savedPersonalInformation = draft;
  }

  @override
  Future<void> saveDailyTargets(DailyTargetsDraft draft) async {
    savedDailyTargets = draft;
  }

  @override
  Future<void> saveMeasurementSystem(MeasurementSystem system) async {
    savedMeasurementSystem = system;
  }
}

class FakeAuthService extends AuthService {
  bool didSignOut = false;

  @override
  Future<void> signOut() async {
    didSignOut = true;
  }
}

class FakePremiumService extends PremiumService {
  FakePremiumService({this.subscription, this.invoices = const []});

  SubscriptionEntity? subscription;
  List<SubscriptionInvoiceEntity> invoices;
  SubscriptionTerm? subscribedTerm;
  bool didCancel = false;
  PremiumException? subscribeError;

  @override
  PremiumCustomer get customer => const PremiumCustomer(
    name: 'Von Doe',
    email: 'von@floww.app',
    uid: 'test-uid',
  );

  @override
  Stream<PremiumSnapshot> watchSnapshot() => Stream.value(
    PremiumSnapshot(
      features: PremiumService.features,
      plans: PremiumService.plans,
      subscription: subscription,
      invoices: invoices,
    ),
  );

  @override
  Future<SubscriptionEntity> subscribe(
    SubscriptionTerm term, {
    DateTime? from,
  }) async {
    final error = subscribeError;
    if (error != null) throw error;
    subscribedTerm = term;
    final plan = planFor(term);
    final start = from ?? DateTime(2026, 1, 12);
    subscription = buildSubscription(
      term: term,
      price: testPriceFor(term),
      periodLabel: plan.periodLabel,
      planLabel: plan.planLabel,
      startedAt: start,
      renewsOn: term.periodEndFrom(start),
      trialEndsOn: start.add(const Duration(days: testTrialDays)),
    );
    return subscription!;
  }

  @override
  Future<SubscriptionEntity?> restore() async => subscription;

  @override
  Stream<SubscriptionEntity?> watchSubscription() => Stream.value(subscription);

  @override
  String? get userId => null;

  @override
  Stream<String?> watchUserId() => Stream.value(null);

  @override
  Future<void> identify(String? uid) async {}

  @override
  Future<List<StoreOffer>> loadOffers() async => offers;

  List<StoreOffer> offers = const [
    StoreOffer(
      term: SubscriptionTerm.monthly,
      productId: AppSubscription.monthlyPlanId,
      price: testMonthlyPrice,
      priceLabel: '₹499',
      currencyCode: 'INR',
      freeTrialLabel: '7-day free trial',
    ),
    StoreOffer(
      term: SubscriptionTerm.yearly,
      productId: AppSubscription.yearlyPlanId,
      price: testYearlyPrice,
      priceLabel: '₹3,999',
      currencyCode: 'INR',
    ),
  ];

  bool didOpenManage = false;

  @override
  Future<bool> openManageSubscription() async {
    didOpenManage = true;
    return true;
  }

  Future<void> cancel() async {
    didCancel = true;
    final current = subscription;
    if (current == null) return;
    subscription = buildSubscription(
      status: SubscriptionStatus.cancelled,
      term: current.term,
      price: current.price,
      periodLabel: current.periodLabel,
      planLabel: current.planLabel,
      startedAt: current.startedAt,
      renewsOn: current.renewsOn,
    );
  }
}

class FakeInvoicePdfService extends InvoicePdfService {
  FakeInvoicePdfService({this.failure});

  final Object? failure;
  SubscriptionInvoiceEntity? builtInvoice;
  List<SubscriptionInvoiceEntity>? builtStatement;
  PremiumCustomer? customer;

  static final Uint8List bytes = Uint8List.fromList([1, 2, 3, 4]);

  @override
  Future<InvoiceDocument> buildInvoice(
    SubscriptionInvoiceEntity invoice, {
    required PremiumCustomer customer,
    InvoiceStore store = InvoiceStore.appStore,
  }) async {
    if (failure != null) throw failure!;
    builtInvoice = invoice;
    this.customer = customer;
    return InvoiceDocument(bytes: bytes, fileName: 'invoice');
  }

  @override
  Future<InvoiceDocument> buildStatement(
    List<SubscriptionInvoiceEntity> invoices, {
    required PremiumCustomer customer,
    DateTime? generatedOn,
    InvoiceStore store = InvoiceStore.appStore,
  }) async {
    if (failure != null) throw failure!;
    builtStatement = invoices;
    this.customer = customer;
    return InvoiceDocument(bytes: bytes, fileName: 'statement');
  }
}

class FakeShareService extends ShareService {
  FakeShareService({this.failure});

  final Object? failure;
  final List<String> sharedNames = [];
  String? sharedMimeType;

  @override
  Future<void> shareFile(
    Uint8List bytes, {
    required String name,
    required String extension,
    required String mimeType,
    String? text,
    String failureMessage = 'Could not prepare your file. Please try again.',
  }) async {
    if (failure != null) throw failure!;
    sharedNames.add('$name$extension');
    sharedMimeType = mimeType;
  }

  @override
  Future<SavedFile> saveFile(
    Uint8List bytes, {
    required String name,
    required String extension,
    String failureMessage = 'Could not save your file. Please try again.',
  }) async {
    if (failure != null) throw failure!;
    sharedNames.add('$name$extension');
    return SavedFile(
      name: '$name$extension',
      path: '/tmp/$name$extension',
      location: SavedFileLocation.appFolder,
    );
  }

  @override
  Future<void> openFile(String path, {String? mimeType}) async {
    sharedMimeType = mimeType;
  }
}

class FakeInvoicePreviewService extends InvoicePreviewService {
  FakeInvoicePreviewService();

  static final Uint8List pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/iZk9HQAAAABJRU5ErkJggg==',
  );

  int rasterized = 0;

  @override
  Future<List<Uint8List>> rasterize(Uint8List pdfBytes) async {
    rasterized++;
    return [pixel];
  }
}

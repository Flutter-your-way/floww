import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_constants.dart';
import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/core/wave/views/wave_voice_sheet.dart';
import 'package:floww/config/widgets/buttons/radio_select_button/custom_radio_select_button.dart';
import 'package:floww/config/widgets/buttons/select_buttons/custom_select_card_button.dart';
import 'package:floww/config/widgets/buttons/select_buttons/custom_select_button.dart';
import 'package:floww/config/widgets/text_field/custom_text_form_field.dart';
import 'package:floww/config/widgets/text_field/max_length_notice.dart';
import 'package:floww/config/widgets/animations/typewriter_text.dart';
import 'package:floww/core/safety/services/age_policy.dart';

import '../models/onboarding_models.dart';
import '../providers/onboarding_provider.dart';
import '../providers/onboarding_wave_provider.dart';
import 'custom_progress_widget.dart';
import 'custom_date_time_selector.dart';
import 'goal_pace_sheet.dart';
import 'height_input.dart';
import 'onboarding_wave_hover.dart';
import 'onboarding_slider_row.dart';
import 'onboarding_yes_no.dart';
import 'pain_areas_input.dart';
import 'sleep_duration_summary.dart';
import 'package:floww/config/constants/app_icons.dart';

class OnboardingQuestionRenderer extends StatefulWidget {
  final OnboardingQuestion question;

  const OnboardingQuestionRenderer({super.key, required this.question});

  @override
  State<OnboardingQuestionRenderer> createState() =>
      _OnboardingQuestionRendererState();
}

class _OnboardingQuestionRendererState
    extends State<OnboardingQuestionRenderer> {
  static const TextStyle _sliderValueStyle = TextStyle(
    fontSize: 64,
    height: 1.0,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    fontFamily: 'PlusJakartaSans',
  );
  static const TextStyle _sliderSuffixStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w500,
    color: Color(0xFF919191),
    fontFamily: 'HankenGrotesk',
  );

  bool _showSubtitle = false;
  bool _showOptions = false;
  bool _started = false;
  late final OnboardingWaveProvider _waveRef;

  @override
  void initState() {
    super.initState();
    _waveRef = context.read<OnboardingProvider>().wave;
    _waveRef.addListener(_startWhenReady);
    _startWhenReady();
  }

  @override
  void didUpdateWidget(covariant OnboardingQuestionRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.id != widget.question.id) {
      setState(() {
        _showSubtitle = false;
        _showOptions = false;
        _started = false;
      });
      _startWhenReady();
    }
  }

  @override
  void dispose() {
    _waveRef.removeListener(_startWhenReady);
    super.dispose();
  }

  void _startWhenReady() {
    if (_started || !mounted) return;
    if (_waveRef.isHolding && _isCurrent) return;
    _started = true;
    _checkInitialState();
  }

  void _checkInitialState() {
    if (widget.question.title.isEmpty) {
      setState(() {
        _showSubtitle = true;
        _showOptions = true;
      });
      _finishAsking();
      return;
    }
    setState(() => _showSubtitle = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final subtitle = context.read<OnboardingProvider>().subtitleFor(
        widget.question,
      );
      if (subtitle != null) return;
      setState(() => _showOptions = true);
      _finishAsking();
    });
  }

  void _finishAsking() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<OnboardingProvider>();
      if (provider.currentQuestion.id != widget.question.id) return;
      provider.wave.finishAsking();
    });
  }

  OnboardingWaveProvider get _wave =>
      Provider.of<OnboardingProvider>(context, listen: false).wave;

  bool get _isCurrent =>
      Provider.of<OnboardingProvider>(
        context,
        listen: false,
      ).currentQuestion.id ==
      widget.question.id;

  bool get _isFullScreenStep =>
      widget.question.inputType == InputType.loading ||
      widget.question.inputType == InputType.summary;

  @override
  Widget build(BuildContext context) {
    if (_isFullScreenStep) return const SizedBox.shrink();
    final subtitle = context.select<OnboardingProvider, String?>(
      (provider) => provider.subtitleFor(widget.question),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: _wave,
          builder: (context, child) {
            final current = _isCurrent;
            final line = current ? _wave.line : null;
            final speaking = line != null || (current && _wave.isHolding);
            return AnimatedSize(
              duration: speaking
                  ? AppMotion.onboardingBubbleIn
                  : AppMotion.onboardingSettle,
              curve: speaking
                  ? AppMotion.onboardingBubbleInCurve
                  : AppMotion.onboardingSettleCurve,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedOpacity(
                        opacity: speaking ? 0 : 1,
                        duration: speaking
                            ? AppMotion.onboardingBubbleOut
                            : AppMotion.onboardingTitleReturn,
                        curve: speaking
                            ? Curves.easeOut
                            : AppMotion.onboardingTitleReturnCurve,
                        child: child,
                      ),
                      Transform.translate(
                        offset: const Offset(0, -AppGlass.bubbleLift),
                        child: IgnorePointer(
                          ignoring: line == null,
                          child: RepaintBoundary(
                            child: OnboardingWaveBubble(
                              line: line,
                              turn: _wave.turn,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: line == null
                        ? AppSpacing.xl5
                        : AppGlass.bubbleGap - AppGlass.bubbleLift,
                  ),
                ],
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.question.title.isNotEmpty)
                Text(
                  widget.question.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'PlusJakartaSans',
                  ),
                ),
              if (subtitle != null) ...[
                SizedBox(height: AppSpacing.md),
                if (_showSubtitle)
                  TypewriterText(
                    text: subtitle,
                    textAlign: TextAlign.center,
                    speed: AppMotion.onboardingSubtitleType,
                    byWord: true,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                      color: Color(0xFF919191),
                      fontFamily: 'HankenGrotesk',
                    ),
                    onFinished: () {
                      setState(() {
                        _showOptions = true;
                      });
                      _finishAsking();
                    },
                  )
                else
                  // Invisible placeholder to maintain layout structure
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                      color: Colors.transparent,
                      fontFamily: 'HankenGrotesk',
                    ),
                  ),
              ],
            ],
          ),
        ),
        Expanded(
          child: AnimatedOpacity(
            opacity: _showOptions ? 1.0 : 0.0,
            duration: AppMotion.onboardingOptionsIn,
            child: SingleChildScrollView(
              child: _buildInputWidget(context, widget.question),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputWidget(BuildContext context, OnboardingQuestion q) {
    final provider = context.watch<OnboardingProvider>();
    final currentValue = provider.getAnswer(q.id);

    switch (q.inputType) {
      case InputType.multiQuestion:
        final sleepDuration = provider.sleepDurationFor(q.id);
        return Column(
          children: [
            ...(q.subQuestions ?? []).map((subQ) {
              final bool showTitle =
                  subQ.title.isNotEmpty &&
                  subQ.title != q.title &&
                  subQ.inputType != InputType.timePicker &&
                  subQ.inputType != InputType.datePicker &&
                  subQ.inputType != InputType.inlineSlider &&
                  subQ.inputType != InputType.painAreas;
              if (subQ.inputType == InputType.yesNo) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: OnboardingYesNoCard(
                    question: subQ.title,
                    value: provider.getAnswer(subQ.id) as String?,
                    onChanged: (answer) => provider.setAnswer(subQ.id, answer),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showTitle) ...[
                      const SizedBox(height: 32),
                      Center(
                        child: Text(
                          subQ.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: 'PlusJakartaSans',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _buildInputWidget(context, subQ),
                  ],
                ),
              );
            }),
            if (sleepDuration != null)
              SleepDurationSummary(duration: sleepDuration),
          ],
        );

      case InputType.text:
        final textAnswer = currentValue as String?;
        final maxLength = q.isLongText
            ? AppLimits.onboardingNoteMaxLength
            : AppLimits.displayNameMaxLength;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextFormField(
              key: ValueKey('${q.id}-${_spoken[q.id] ?? 0}'),
              hintText: q.isLongText ? 'Type or tap the mic' : 'Enter answer',
              initialValue: textAnswer,
              onChanged: (val) => provider.setAnswer(q.id, val),
              textInputAction: TextInputAction.done,
              textCapitalization: q.isLongText
                  ? TextCapitalization.sentences
                  : TextCapitalization.words,
              maxLength: maxLength,
              suffixIcon: q.isLongText
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: CircularHeaderButton(
                        icon: AppIcons.mic,
                        iconSize: AppIconSizes.sm,
                        onPressed: () => _dictate(provider, q, maxLength),
                      ),
                    )
                  : null,
            ),
            MaxLengthNotice(
              length: textAnswer?.length ?? 0,
              maxLength: maxLength,
            ),
          ],
        );

      case InputType.cardSelect:
        return Column(
          children: (q.options ?? []).map((option) {
            final isSelected = currentValue == option.title;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: CustomSelectCardButton(
                title: option.title,
                description: option.description,
                iconData: option.icon,
                isSelected: isSelected,
                onTap: () {
                  final opensPace =
                      !isSelected && provider.hasGoalPace(q.id, option.title);
                  final previous = provider.getAnswer(q.id);
                  provider.toggleAnswer(q.id, option.title, react: !opensPace);
                  if (!opensPace) return;
                  GoalPaceSheet.show(
                    context,
                    questionId: q.id,
                    option: option.title,
                  ).then((_) {
                    if (mounted) provider.reactTo(q.id, previous);
                  });
                },
              ),
            );
          }).toList(),
        );

      case InputType.singleSelect:
        return Column(
          children: (q.options ?? []).map((option) {
            final isSelected = currentValue == option.title;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: CustomRadioSelectButton(
                title: option.title,
                description: option.description,
                isSelected: isSelected,
                onTap: () {
                  provider.setAnswer(q.id, option.title);
                },
              ),
            );
          }).toList(),
        );

      case InputType.multiSelectPill:
        return Wrap(
          spacing: 12.0,
          runSpacing: 12.0,
          alignment: WrapAlignment.center,
          children: (q.options ?? []).map((option) {
            final List<String> currentList =
                (currentValue as List<dynamic>?)?.cast<String>() ?? [];
            final isSelected = currentList.contains(option.title);
            return CustomSelectButton(
              text: option.title,
              isSelected: isSelected,
              onTap: () {
                provider.toggleMultiSelectAnswer(q.id, option.title);
              },
            );
          }).toList(),
        );

      case InputType.multiSelect:
        return Column(
          children: (q.options ?? []).map((option) {
            final List<String> currentList =
                (currentValue as List<dynamic>?)?.cast<String>() ?? [];
            final isSelected = currentList.contains(option.title);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: CustomRadioSelectButton(
                title: option.title,
                description: option.description,
                isSelected: isSelected,
                onTap: () {
                  // For multi-select, tap toggles it in the list
                  provider.toggleMultiSelectAnswer(q.id, option.title);
                },
              ),
            );
          }).toList(),
        );

      case InputType.yesNo:
        return Center(
          child: OnboardingYesNoSwitch(
            value: currentValue as String?,
            onChanged: (answer) => provider.setAnswer(q.id, answer),
          ),
        );

      case InputType.numberSlider:
        final isUnsure = currentValue == OnboardingQuestion.unsureAnswer;
        final double val = currentValue is num
            ? currentValue.toDouble()
            : q.initialValue ?? q.min ?? 0.0;
        if (currentValue == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            provider.initAnswer(q.id, val);
          });
        }
        if (q.allowsUnsure) {
          return Column(
            children: [
              Opacity(
                opacity: isUnsure ? AppOpacity.disabled : 1,
                child: CustomProgressWidget(
                  value: val,
                  min: q.min ?? 0.0,
                  max: q.max ?? 100.0,
                  mainText: val.toInt().toString(),
                  suffixText: q.suffixText,
                  mainTextStyle: _sliderValueStyle,
                  suffixTextStyle: _sliderSuffixStyle,
                  onChanged: (newVal) => provider.setAnswer(q.id, newVal),
                  onDecrease: () => provider.setAnswer(
                    q.id,
                    (val - q.step).clamp(q.min ?? 0.0, q.max ?? 100.0),
                  ),
                  onIncrease: () => provider.setAnswer(
                    q.id,
                    (val + q.step).clamp(q.min ?? 0.0, q.max ?? 100.0),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              CustomSelectButton(
                text: OnboardingQuestion.unsureAnswer,
                isSelected: isUnsure,
                onTap: () => provider.setAnswer(
                  q.id,
                  isUnsure ? val : OnboardingQuestion.unsureAnswer,
                ),
              ),
            ],
          );
        }
        if (q.allowsFeet) {
          return HeightInput(
            question: q,
            value: val,
            mainTextStyle: _sliderValueStyle,
            suffixTextStyle: _sliderSuffixStyle,
          );
        }
        return CustomProgressWidget(
          value: val,
          min: q.min ?? 0.0,
          max: q.max ?? 100.0,
          mainText: val.toInt().toString(),
          suffixText: q.suffixText,
          mainTextStyle: _sliderValueStyle,
          suffixTextStyle: _sliderSuffixStyle,
          onChanged: (newVal) => provider.setAnswer(q.id, newVal),
          onDecrease: () => provider.setAnswer(
            q.id,
            (val - 1).clamp(q.min ?? 0.0, q.max ?? 100.0),
          ),
          onIncrease: () => provider.setAnswer(
            q.id,
            (val + 1).clamp(q.min ?? 0.0, q.max ?? 100.0),
          ),
        );

      case InputType.inlineSlider:
        final isUnsureInline = currentValue == OnboardingQuestion.unsureAnswer;
        final double val = currentValue is num
            ? currentValue.toDouble()
            : q.min ?? 0.0;
        if (currentValue == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            provider.initAnswer(q.id, val);
          });
        }

        String formattedValue;
        if (q.id == 'steps_target') {
          final intValue = val.toInt();
          final str = intValue.toString();
          if (str.length > 3) {
            formattedValue =
                '${str.substring(0, str.length - 3)},${str.substring(str.length - 3)}';
          } else {
            formattedValue = str;
          }
        } else if (isUnsureInline) {
          formattedValue = OnboardingQuestion.unsureAnswer;
        } else {
          formattedValue = val.toInt().toString();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingSliderRow(
              title: q.title,
              valueText: formattedValue,
              value: val,
              min: q.min ?? 0.0,
              max: q.max ?? 100.0,
              suffixText: q.suffixText,
              dimmed: isUnsureInline,
              onChanged: (newVal) {
                final snapped = q.step == 1
                    ? newVal.roundToDouble()
                    : (newVal / q.step).round() * q.step;
                if (snapped == currentValue) return;
                provider.setAnswer(q.id, snapped);
              },
            ),
            if (q.allowsUnsure) ...[
              SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: CustomSelectButton(
                  text: OnboardingQuestion.unsureAnswer,
                  isSelected: isUnsureInline,
                  onTap: () => provider.setAnswer(
                    q.id,
                    isUnsureInline ? val : OnboardingQuestion.unsureAnswer,
                  ),
                ),
              ),
            ],
          ],
        );

      case InputType.painAreas:
        return PainAreasInput(question: q);

      case InputType.datePicker:
      case InputType.timePicker:
        final bool isDate = q.inputType == InputType.datePicker;
        return _buildDateTimePicker(context, provider, currentValue, isDate, q);

      case InputType.permission:
        return Column(
          children: (q.options ?? []).map((option) {
            final isSelected = currentValue == option.title;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: CustomRadioSelectButton(
                title: option.title,
                isSelected: isSelected,
                onTap: () => provider.setAnswer(q.id, option.title),
              ),
            );
          }).toList(),
        );

      case InputType.loading:
      case InputType.summary:
        return const SizedBox.shrink();
    }
  }

  final Map<String, int> _spoken = {};

  Future<void> _dictate(
    OnboardingProvider provider,
    OnboardingQuestion q,
    int maxLength,
  ) async {
    final words = await showWaveVoiceSheet(context);
    if (!mounted || words == null || words.trim().isEmpty) return;
    final current = (provider.getAnswer(q.id) as String? ?? '').trim();
    final text = [
      current,
      words.trim(),
    ].where((part) => part.isNotEmpty).join(' ');
    provider.setAnswer(
      q.id,
      text.length > maxLength ? text.substring(0, maxLength) : text,
    );
    setState(() => _spoken[q.id] = (_spoken[q.id] ?? 0) + 1);
  }

  Widget _buildDateTimePicker(
    BuildContext context,
    OnboardingProvider provider,
    dynamic currentValue,
    bool isDate,
    OnboardingQuestion q,
  ) {
    // Determine the icon and title based on the question title (basic heuristic)
    IconData leadingIcon = AppIcons.calendar;
    final lowerTitle = q.title.toLowerCase();
    bool isYearOnly = false;
    String selectorTitle = 'Select';

    if (isDate) {
      leadingIcon = AppIcons.calendar;
      if (q.id == AgePolicy.birthDateId) {
        selectorTitle = 'Birthday';
      } else {
        selectorTitle = 'Date';
      }
    } else {
      leadingIcon = AppIcons.timer;
      if (lowerTitle.contains('sleep') || lowerTitle.contains('bed')) {
        leadingIcon = AppIcons.sleep;
        selectorTitle = 'Bedtime';
      } else if (lowerTitle.contains('wake') ||
          lowerTitle.contains('morning')) {
        leadingIcon = AppIcons.sunlight;
        selectorTitle = 'Wake Up Time';
      } else {
        selectorTitle = 'Time';
      }
    }

    return CustomDateTimeSelector(
      title: selectorTitle,
      leadingIcon: leadingIcon,
      currentValue: currentValue as DateTime?,
      isDate: isDate,
      isYearOnly: isYearOnly,
      initialDate: q.id == AgePolicy.birthDateId
          ? AgePolicy.defaultBirthDate
          : null,
      minimumDate: q.id == AgePolicy.birthDateId
          ? AgePolicy.earliestBirthDate()
          : null,
      maximumDate: q.id == AgePolicy.birthDateId
          ? AgePolicy.latestPickableDate()
          : null,
      onChanged: (newDateTime) {
        provider.setAnswer(q.id, newDateTime);
      },
    );
  }
}

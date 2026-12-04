import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../logic/app_bloc.dart';

const ink = Color(0xff1B2B25),
    forest = Color(0xff315C4C),
    muted = Color(0xff78827B),
    line = Color(0xffE6EAE4),
    canvas = Color(0xffF7F8F4),
    lime = Color(0xffDDF06A);

class AppShell extends StatelessWidget {
  const AppShell({super.key});
  @override
  Widget build(BuildContext context) => BlocListener<AppBloc, AppState>(
    listenWhen: (a, b) => a.message != b.message || a.error != b.error,
    listener: (context, state) {
      final msg = state.error ?? state.message;
      if (msg != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
        );
      }
      if (state.step == 4 && state.message == 'Feedback submitted securely') {
        Future.delayed(const Duration(seconds: 3), () {
          if (context.mounted && context.read<AppBloc>().state.step == 4) {
            context.read<AppBloc>().add(ResetForNext());
          }
        });
      }
    },
    child: BlocBuilder<AppBloc, AppState>(
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(.025, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: state.owner == null
                ? const LoginPage(key: ValueKey('login'))
                : WorkflowPage(key: const ValueKey('workflow'), state: state),
          ),
        ),
      ),
    ),
  );
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppBloc>().state;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandMark(),
                    const SizedBox(width: 10),
                    const Text(
                      'fieldnote',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'PRIVATE WORKSPACE',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.4,
                        color: muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                Container(
                  width: double.infinity,
                  height: box.maxHeight * .36,
                  constraints: const BoxConstraints(
                    minHeight: 210,
                    maxHeight: 320,
                  ),
                  decoration: BoxDecoration(
                    color: forest,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -15,
                        top: -22,
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .1),
                              width: 25,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24,
                        bottom: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Text(
                                'FEEDBACK, WITH CONTEXT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  letterSpacing: 1.1,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Every detail\nmoves us forward.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 29,
                                height: 1.12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -.7,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 25,
                        bottom: 40,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: const BoxDecoration(
                            color: lime,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.north_east_rounded,
                            color: ink,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'A better way to\nlisten and learn.',
                  style: TextStyle(
                    fontSize: 31,
                    height: 1.14,
                    letterSpacing: -1.1,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Capture clear, actionable feedback from your users. Your workspace stays private on this device.',
                  style: TextStyle(fontSize: 15, height: 1.55, color: muted),
                ),
                const SizedBox(height: 23),
                Row(
                  children: const [
                    FeatureChip(
                      icon: Icons.lock_outline_rounded,
                      text: 'Private by design',
                    ),
                    SizedBox(width: 9),
                    FeatureChip(
                      icon: Icons.offline_bolt_outlined,
                      text: 'Works offline',
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: FilledButton(
                    onPressed: state.busy
                        ? null
                        : () => context.read<AppBloc>().add(SignInPressed()),
                    style: FilledButton.styleFrom(
                      backgroundColor: ink,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: state.busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GoogleGlyph(),
                              SizedBox(width: 11),
                              Text(
                                'Continue with Google',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: Text(
                    'Only the workspace owner can collect and export entries.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WorkflowPage extends StatelessWidget {
  const WorkflowPage({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
        child: Row(
          children: [
            const BrandMark(),
            const SizedBox(width: 10),
            const Text(
              'fieldnote',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: ink,
              ),
            ),
            const Spacer(),
            if (state.step != 4)
              IconButton(
                onPressed: () => context.read<AppBloc>().add(ExportPressed()),
                tooltip: 'Export all feedback',
                icon: const Icon(Icons.file_download_outlined, color: ink),
              ),
            PopupMenuButton<String>(
              onSelected: (_) => context.read<AppBloc>().add(SignOutPressed()),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'out', child: Text('Sign out')),
              ],
              child: CircleAvatar(
                radius: 17,
                backgroundColor: const Color(0xffE9EEE7),
                child: Text(
                  state.owner?.substring(0, 1).toUpperCase() ?? 'O',
                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      if (state.step != 4) Container(height: 1, color: line),
      if (state.step != 4)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Row(
            children: [
              Text(
                '${state.count} ${state.count == 1 ? 'entry' : 'entries'} collected',
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                'STEP ${state.step} OF 3',
                style: const TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      if (state.step != 4)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: List.generate(
              3,
              (i) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
                  height: 3,
                  decoration: BoxDecoration(
                    color: i < state.step ? forest : line,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
        ),
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: switch (state.step) {
            1 => DetailsStep(key: const ValueKey(1)),
            2 => DescriptionStep(key: const ValueKey(2)),
            3 => MediaStep(key: const ValueKey(3)),
            _ => const ThanksStep(key: ValueKey(4)),
          },
        ),
      ),
    ],
  );
}

class DetailsStep extends StatelessWidget {
  const DetailsStep({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppBloc>().state;
    return StepLayout(
      eyebrow: 'LET’S START WITH THE BASICS',
      title: 'Who are we\nhearing from?',
      subtitle: 'A few details help us follow up if we need more context.',
      child: Column(
        children: [
          Field(
            label: 'FULL NAME',
            hint: 'e.g. Alex Morgan',
            icon: Icons.person_outline,
            value: s.name,
            field: 'name',
          ),
          const SizedBox(height: 14),
          Field(
            label: 'EMAIL ADDRESS',
            hint: 'alex@example.com',
            icon: Icons.mail_outline,
            value: s.email,
            field: 'email',
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          Field(
            label: 'PHONE NUMBER',
            hint: '+1 (555) 000-0000',
            icon: Icons.call_outlined,
            value: s.phone,
            field: 'phone',
            keyboard: TextInputType.phone,
            optional: true,
          ),
        ],
      ),
      onNext: () => context.read<AppBloc>().add(NextPressed()),
    );
  }
}

class DescriptionStep extends StatelessWidget {
  const DescriptionStep({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppBloc>().state;
    return StepLayout(
      eyebrow: 'TELL US WHAT HAPPENED',
      title: 'What got in\nyour way?',
      subtitle: 'The clearer the picture, the faster we can make it right.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TYPE OF FEEDBACK',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.1,
              color: muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            children: ['Bug report', 'Something confusing', 'Feature idea']
                .map(
                  (x) => ChoiceChip(
                    label: Text(x),
                    selected: s.issue == x,
                    onSelected: (_) =>
                        context.read<AppBloc>().add(FieldChanged('issue', x)),
                    selectedColor: const Color(0xffE5EEE7),
                    side: BorderSide(color: s.issue == x ? forest : line),
                    labelStyle: TextStyle(
                      color: s.issue == x ? forest : muted,
                      fontSize: 12,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 21),
          const Text(
            'DESCRIPTION',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.1,
              color: muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          TextFormField(
            initialValue: s.description,
            maxLines: 7,
            minLines: 5,
            maxLength: 1000,
            onChanged: (v) =>
                context.read<AppBloc>().add(FieldChanged('description', v)),
            decoration: const InputDecoration(
              hintText: 'What were you trying to do? What happened instead?',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
      onNext: () => context.read<AppBloc>().add(NextPressed()),
    );
  }
}

class MediaStep extends StatelessWidget {
  const MediaStep({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppBloc>().state;
    return StepLayout(
      eyebrow: 'A PICTURE HELPS',
      title: 'Show us the\nfull picture.',
      subtitle:
          'Attach screenshots, photos or videos. They stay on this device.',
      // ignore: sort_child_properties_last
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(19),
            onTap: () => context.read<AppBloc>().add(MediaPressed()),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xffF0F4ED),
                border: Border.all(color: const Color(0xffDDE5DB)),
                borderRadius: BorderRadius.circular(19),
              ),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: forest,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    s.media.isEmpty ? 'Add photos or videos' : 'Add more media',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: ink,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Choose from your library',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...s.media.map(
            (path) => Container(
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: line),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    size: 17,
                    color: forest,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      path.split(Platform.pathSeparator).last,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const Icon(Icons.check_circle, size: 17, color: forest),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_outlined, size: 15, color: muted),
              SizedBox(width: 5),
              Text(
                'Media is stored privately on this device',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ],
      ),
      onNext: () => context.read<AppBloc>().add(SubmitPressed()),
      nextLabel: 'Submit feedback',
      showBack: true,
    );
  }
}

class ThanksStep extends StatelessWidget {
  const ThanksStep({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: const BoxDecoration(
              color: Color(0xffE7F0E6),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, size: 42, color: forest),
          ),
          const SizedBox(height: 25),
          const Text(
            'Thanks for\nspeaking up.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 34,
              height: 1.12,
              fontWeight: FontWeight.w700,
              color: ink,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your feedback is saved securely. It helps us make things better for everyone.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.5, color: muted),
          ),
          const SizedBox(height: 24),
          const Text(
            'Ready for the next one…',
            style: TextStyle(
              color: forest,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: forest),
          ),
        ],
      ),
    ),
  );
}

class StepLayout extends StatelessWidget {
  const StepLayout({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.onNext,
    this.nextLabel = 'Continue',
    this.showBack = false,
  });
  final String eyebrow, title, subtitle, nextLabel;
  final Widget child;
  final VoidCallback onNext;
  final bool showBack;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: forest,
                  fontSize: 10,
                  letterSpacing: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 32,
                  height: 1.11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.9,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: const TextStyle(color: muted, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 26),
              child,
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
        child: Row(
          children: [
            if (showBack) ...[
              IconButton(
                onPressed: () => context.read<AppBloc>().add(BackPressed()),
                icon: const Icon(Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xffEDEFEB),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: SizedBox(
                height: 53,
                child: FilledButton(
                  onPressed: onNext,
                  child: BlocBuilder<AppBloc, AppState>(
                    builder: (context, s) => s.busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            nextLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class Field extends StatelessWidget {
  const Field({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.value,
    required this.field,
    this.keyboard = TextInputType.text,
    this.optional = false,
  });
  final String label, hint, value, field;
  final IconData icon;
  final TextInputType keyboard;
  final bool optional;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.1,
              color: muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (optional) ...[
            const SizedBox(width: 6),
            const Text('OPTIONAL', style: TextStyle(fontSize: 9, color: muted)),
          ],
        ],
      ),
      const SizedBox(height: 8),
      TextFormField(
        key: ValueKey(field),
        initialValue: value,
        keyboardType: keyboard,
        onChanged: (v) => context.read<AppBloc>().add(FieldChanged(field, v)),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, size: 19, color: muted),
        ),
      ),
    ],
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 31,
    height: 31,
    decoration: BoxDecoration(
      color: forest,
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Icon(Icons.forum_outlined, size: 17, color: Colors.white),
  );
}

class FeatureChip extends StatelessWidget {
  const FeatureChip({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      children: [
        Icon(icon, size: 14, color: forest),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: ink,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class GoogleGlyph extends StatelessWidget {
  const GoogleGlyph({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
    ),
    child: const Text(
      'G',
      style: TextStyle(
        fontWeight: FontWeight.w800,
        color: Color(0xff4285F4),
        fontSize: 14,
      ),
    ),
  );
}

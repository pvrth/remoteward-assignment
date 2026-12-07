import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../logic/app_bloc.dart';

const ink = Color(0xff2D251F),
    terracotta = Color(0xffB85E2A),
    muted = Color(0xff81776F),
    line = Color(0xffEFE3D8),
    canvas = Color(0xffFFFAF5),
    apricot = Color(0xffF6C98F);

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
      builder: (context, box) => Stack(
        fit: StackFit.expand,
        children: [
          const ForestBackground(),
          SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(25, 22, 25, 24),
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
                            fontFamily: 'Newsreader',
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Container(
                      width: double.infinity,
                      height: box.maxHeight * .32,
                      constraints: const BoxConstraints(
                        minHeight: 190,
                        maxHeight: 280,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffFCEBDD),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: CustomPaint(
                        painter: BookPagePainter(),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -28,
                              top: -38,
                              child: Container(
                                width: 190,
                                height: 190,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: terracotta.withValues(alpha: .08),
                                    width: 30,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 24,
                              top: 18,
                              child: Transform.rotate(
                                angle: .045,
                                child: Container(
                                  width: 124,
                                  height: 154,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ink.withValues(alpha: .09),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              color: const Color(0xffFCEBDD),
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                            ),
                                            child: const Icon(
                                              Icons.sticky_note_2_outlined,
                                              size: 13,
                                              color: terracotta,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'ENTRY 01',
                                            style: TextStyle(
                                              fontSize: 7,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: .6,
                                              color: muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 9),
                                      Container(height: 1, color: line),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'A fresh\nperspective',
                                        style: TextStyle(
                                          color: ink,
                                          fontFamily: 'Newsreader',
                                          fontSize: 13,
                                          height: 1.03,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        height: 3,
                                        width: 78,
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF3E6DC),
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        height: 3,
                                        width: 92,
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF3E6DC),
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        height: 3,
                                        width: 58,
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF3E6DC),
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 11,
                                            color: terracotta,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Saved to notes',
                                            style: TextStyle(
                                              fontSize: 7,
                                              color: muted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 21,
                              bottom: 21,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Listen closely.\nMove forward.',
                                    style: TextStyle(
                                      color: ink,
                                      fontFamily: 'Newsreader',
                                      fontSize: 25,
                                      height: 1.02,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: 22,
                              bottom: 18,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: apricot,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.north_east_rounded,
                                  color: ink,
                                  size: 21,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 82),
                    const Text(
                      'Make every insight\ncount.',
                      style: TextStyle(
                        fontFamily: 'Newsreader',
                        fontSize: 36,
                        height: 1.02,
                        letterSpacing: -1,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Collect useful feedback, keep it organized, and turn what you hear into your next step.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: FilledButton(
                        onPressed: state.busy
                            ? null
                            : () =>
                                  context.read<AppBloc>().add(SignInPressed()),
                        style: FilledButton.styleFrom(
                          backgroundColor: terracotta,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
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
                        'Private workspace · Sign in with your Google account',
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
        ],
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
                fontFamily: 'Newsreader',
                fontWeight: FontWeight.w600,
                fontSize: 20,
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
                backgroundColor: const Color(0xffFCEBDD),
                child: Text(
                  state.owner?.substring(0, 1).toUpperCase() ?? 'O',
                  style: const TextStyle(
                    color: terracotta,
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
                state.step == 1 ? 'NEW FEEDBACK' : 'STEP ${state.step} OF 3',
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
                    color: i < state.step ? terracotta : line,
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
      title: 'Start a new\nfeedback entry.',
      subtitle: 'First, tell us who experienced the issue. The next steps capture what happened and any screenshots.',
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
                    selectedColor: const Color(0xffFCEBDD),
                    side: BorderSide(color: s.issue == x ? terracotta : line),
                    labelStyle: TextStyle(
                      color: s.issue == x ? terracotta : muted,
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
            onTap: s.busy
                ? null
                : () => context.read<AppBloc>().add(MediaPressed()),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xffFFFAF5),
                border: Border.all(color: const Color(0xffEFE3D8)),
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
                      color: terracotta,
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
                    color: terracotta,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      path.contains('\n')
                          ? path.split('\n').first
                          : path.split(Platform.pathSeparator).last,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const Icon(Icons.check_circle, size: 17, color: terracotta),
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
              color: Color(0xffFCEBDD),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, size: 42, color: terracotta),
          ),
          const SizedBox(height: 25),
          const Text(
            'Thanks for\nspeaking up.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Newsreader',
              fontSize: 38,
              height: 1.08,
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
              color: terracotta,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: terracotta),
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
                  color: terracotta,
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
                  fontFamily: 'Newsreader',
                  fontSize: 36,
                  height: 1.05,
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
                  backgroundColor: const Color(0xffFCEBDD),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: SizedBox(
                height: 53,
                child: BlocBuilder<AppBloc, AppState>(
                  builder: (context, s) => FilledButton(
                    onPressed: s.busy ? null : onNext,
                    child: s.busy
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
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(9),
    child: Image.asset(
      'assets/logo.png',
      width: 36,
      height: 36,
      fit: BoxFit.cover,
    ),
  );
}

class ForestBackground extends StatefulWidget {
  const ForestBackground({super.key});

  @override
  State<ForestBackground> createState() => _ForestBackgroundState();
}

class _ForestBackgroundState extends State<ForestBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leaves = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _leaves.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _leaves,
    builder: (context, child) =>
        CustomPaint(painter: ForestPainter(_leaves.value), child: child),
    child: const SizedBox.expand(),
  );
}

class ForestPainter extends CustomPainter {
  ForestPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xffFFFAF5), BlendMode.src);

    final trunkPaint = Paint()
      ..color = const Color(0xffA96E4C).withValues(alpha: .075)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final trunkXPositions = [.012, .075, .29, .5, .71, .925, .988];
    for (var i = 0; i < trunkXPositions.length; i++) {
      final x = size.width * trunkXPositions[i];
      final inward = x < size.width / 2 ? 1.0 : -1.0;
      final isCenterTree = trunkXPositions[i] == .5;
      final isMidgroundTree =
          isCenterTree ||
          trunkXPositions[i] == .29 ||
          trunkXPositions[i] == .71;
      trunkPaint.color = const Color(0xffA96E4C).withValues(
        alpha: isCenterTree ? .045 : (isMidgroundTree ? .035 : .075),
      );
      trunkPaint.strokeWidth = isCenterTree
          ? 5
          : (isMidgroundTree ? 6 : (i.isEven ? 8 : 5));
      final trunk = Path()
        ..moveTo(x, size.height + 16)
        ..cubicTo(
          x - inward * 7,
          size.height * .68,
          x + inward * 7,
          size.height * .3,
          x + inward * 2,
          -20,
        );
      canvas.drawPath(trunk, trunkPaint);

      final branchOne = Path()
        ..moveTo(x, size.height * .7)
        ..quadraticBezierTo(
          x + inward * 17,
          size.height * .61,
          x + inward * 28,
          size.height * .49,
        );
      final branchTwo = Path()
        ..moveTo(x + inward * 2, size.height * .43)
        ..quadraticBezierTo(
          x - inward * 12,
          size.height * .35,
          x - inward * 20,
          size.height * .25,
        );
      trunkPaint.strokeWidth = isCenterTree
          ? 1.7
          : (isMidgroundTree ? 2 : (i.isEven ? 3.5 : 2.5));
      canvas
        ..drawPath(branchOne, trunkPaint)
        ..drawPath(branchTwo, trunkPaint);
    }

    const lanes = [.08, .14, .88, .93, .24, .77, .36, .65, .51];
    final leafPaint = Paint()
      ..color = const Color(0xffD98A52).withValues(alpha: .17)
      ..style = PaintingStyle.fill;
    final stemPaint = Paint()
      ..color = const Color(0xffB96B3A).withValues(alpha: .18)
      ..strokeWidth = 1;
    for (var i = 0; i < lanes.length; i++) {
      final fall = (progress + i * .137) % 1;
      final x = size.width * lanes[i] + math.sin(fall * math.pi * 2 + i) * 14;
      final y = fall * (size.height + 38) - 19;
      final rotation = math.sin(fall * math.pi * 2 + i) * .55;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      final leaf = Path()
        ..moveTo(-8, 0)
        ..quadraticBezierTo(-1, -7, 8, 0)
        ..quadraticBezierTo(1, 7, -8, 0)
        ..close();
      canvas
        ..drawPath(leaf, leafPaint)
        ..drawLine(const Offset(-6, 0), const Offset(6, 0), stemPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ForestPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class BookPagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pageBounds = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(24),
    );
    canvas.save();
    canvas.clipRRect(pageBounds);

    final rulePaint = Paint()
      ..color = const Color(0xffD9A985).withValues(alpha: .22)
      ..strokeWidth = 1;
    for (double y = 30; y < size.height; y += 23) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rulePaint);
    }

    final marginPaint = Paint()
      ..color = const Color(0xffCB8057).withValues(alpha: .24)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(25, 0), Offset(25, size.height), marginPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BookPagePainter oldDelegate) => false;
}

class GoogleGlyph extends StatelessWidget {
  const GoogleGlyph({super.key});
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/google-logo.png',
    width: 20,
    height: 20,
    fit: BoxFit.contain,
  );
}

import 'package:flutter/material.dart';

import '../core/tokens.dart';
import '../data/models.dart';
import '../widgets/primitives.dart';
import '../widgets/sheets.dart';
import 'nav_config.dart';

/// What each role opens, shown under its name in the picker.
String _roleHint(Role r) => switch (r) {
      Role.guest => 'Browse institutes, no account',
      Role.superAdmin => 'All institutes, billing',
      Role.systemAdmin => 'Onboarding and leads',
      Role.classesAdmin => 'Run one institute',
      Role.faculty => 'Timetable and staff',
      Role.teacher => 'Lectures and roll call',
      Role.student => 'Marks, attendance, syllabus',
      Role.parent => "Your child's progress",
    };

/// The profile popup behind the top bar's person icon: sign in, and pick the
/// role to open. Returns the role to show, or null if dismissed. Visitor
/// ([Role.guest]) shows the public entry page only.
///
/// Demo sign-in: no credentials are checked yet. Signing in goes straight to
/// the chosen role's module.
Future<Role?> showProfileSheet(BuildContext context, {required Role current}) async {
  final signedIn = current != Role.guest;
  // Shared by the scrolling form and the pinned button below it.
  // Signed out: preselect the most common sign-in. Signed in: the current role.
  final picked =
      ValueNotifier<Role>(signedIn ? current : Role.classesAdmin);
  final result = await showAppSheet<Role>(
    context: context,
    title: signedIn ? 'Your account' : 'Sign in',
    description: signedIn
        ? 'Signed in as ${current.label}. Switch role or sign out.'
        : 'Sign in to open your dashboard, or continue as a visitor.',
    builder: (sheetContext) => _ProfileForm(current: current, picked: picked),
    footer: (sheetContext) => ValueListenableBuilder<Role>(
      valueListenable: picked,
      builder: (context, role, _) => BigButton(_cta(current, role),
          key: const Key('profile-submit'),
          kind: BtnKind.primary, onPressed: () {
        FocusScope.of(context).unfocus();
        Navigator.of(context).pop(role);
      }),
    ),
  );
  picked.dispose();
  return result;
}

String _cta(Role current, Role picked) {
  final signedIn = current != Role.guest;
  if (picked == Role.guest) {
    return signedIn ? 'Sign out and browse' : 'Continue as visitor';
  }
  if (signedIn) return picked == current ? 'Done' : 'Switch to ${picked.label}';
  return 'Sign in as ${picked.label}';
}

class _ProfileForm extends StatefulWidget {
  final Role current;
  final ValueNotifier<Role> picked;
  const _ProfileForm({required this.current, required this.picked});

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  Role get _picked => widget.picked.value;
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool get _signedIn => widget.current != Role.guest;
  bool get _visitor => _picked == Role.guest;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(_picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_signedIn)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Panel(
              child: Row(
                children: [
                  AvatarBadge(widget.current.label,
                      size: 42, tone: AvatarTone.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Demo account',
                            style: AppType.body(15,
                                weight: FontWeight.w600, color: c.text)),
                        Text(widget.current.label,
                            style: AppType.body(12, color: c.text2)),
                      ],
                    ),
                  ),
                  AppButton('Sign out',
                      small: true,
                      onPressed: () => Navigator.of(context).pop(Role.guest)),
                ],
              ),
            ),
          ),

        // Credentials: hidden for a visitor and once signed in.
        AnimatedSize(
          duration: Motion.base,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _signedIn || _visitor
              ? const SizedBox(width: double.infinity)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _label(context, 'Email or mobile'),
                    TextField(
                      key: const Key('profile-email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.username],
                      textInputAction: TextInputAction.next,
                      decoration:
                          const InputDecoration(hintText: 'you@institute.in'),
                    ),
                    const SizedBox(height: 12),
                    _label(context, 'Password'),
                    TextField(
                      key: const Key('profile-password'),
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(hintText: 'Your password'),
                    ),
                    const SizedBox(height: 6),
                    Text('Demo: any email and password work for now.',
                        style: AppType.body(11.5, color: c.text3)),
                    const SizedBox(height: 18),
                  ],
                ),
        ),

        _label(context, _signedIn ? 'Switch role' : 'Sign in as'),
        for (final r in kRoleOrder)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: _RoleTile(
              role: r,
              selected: r == _picked,
              onTap: () {
                tick();
                setState(() => widget.picked.value = r);
              },
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: AppType.body(11.5,
                weight: FontWeight.w600, color: context.c.text2)),
      );
}

class _RoleTile extends StatelessWidget {
  final Role role;
  final bool selected;
  final VoidCallback onTap;

  const _RoleTile(
      {required this.role, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: Key('role-${role.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(R.sm),
        child: AnimatedContainer(
          duration: Motion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? c.accent.withOpacity(0.08) : c.surface,
            borderRadius: BorderRadius.circular(R.sm),
            border: Border.all(
                color: selected ? c.accent : c.line,
                width: selected ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(role.label,
                        style: AppType.body(14,
                            weight: FontWeight.w600, color: c.text)),
                    const SizedBox(height: 1),
                    Text(_roleHint(role),
                        style: AppType.body(11.5, color: c.text2)),
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: Motion.fast,
                opacity: selected ? 1 : 0,
                child: Icon(Icons.check_circle_rounded,
                    size: 20, color: c.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

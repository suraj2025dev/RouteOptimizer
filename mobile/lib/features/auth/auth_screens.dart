import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../providers.dart';
import '../../widgets/common.dart';

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AutofillGroup(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
              ),
            ),
          ),
        ),
      );
}

const _gap = SizedBox(height: 16);

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    setState(() => _busy = true);
    await runGuarded(context, () => ref.read(sessionProvider.notifier).login(_email.text.trim(), _password.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(title: 'Sign in', children: [
        Icon(Icons.alt_route, size: 64, color: Theme.of(context).colorScheme.primary),
        _gap,
        TextField(
          controller: _email,
          decoration: const InputDecoration(labelText: 'E-mail'),
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
        ),
        _gap,
        TextField(
          controller: _password,
          decoration: const InputDecoration(labelText: 'Password'),
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _submit(),
        ),
        _gap,
        FilledButton(onPressed: _busy ? null : _submit, child: Text(_busy ? 'Signing in…' : 'Sign in')),
        TextButton(onPressed: () => context.push('/auth/forgot'), child: const Text('Forgot password?')),
        const Divider(height: 32),
        OutlinedButton(onPressed: () => context.push('/auth/register'), child: const Text('Create an account')),
        if (AppConfig.allowServerChange) const _ServerButton(),
      ]);
}

/// Test builds: choose the server, e.g. http://192.168.1.20:5080 for a computer on the same Wi-Fi.
class _ServerButton extends ConsumerStatefulWidget {
  const _ServerButton();
  @override
  ConsumerState<_ServerButton> createState() => _ServerButtonState();
}

class _ServerButtonState extends ConsumerState<_ServerButton> {
  Future<void> _edit() async {
    final c = TextEditingController(text: AppConfig.apiBaseUrl);
    final url = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Server'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: c, keyboardType: TextInputType.url, decoration: const InputDecoration(hintText: 'http://192.168.1.20:5080')),
          const SizedBox(height: 8),
          const Text('For a server on your computer: the computer\'s Wi-Fi address and port 5080. The phone must be on the same Wi-Fi.'),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, AppConfig.builtInApiBaseUrl), child: const Text('Default')),
          FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (url == null || url.isEmpty || !mounted) return;
    var u = url.replaceAll(RegExp(r'/+$'), '');
    if (!u.startsWith('http://') && !u.startsWith('https://')) u = 'http://$u';
    if (!RegExp(r':\d+$').hasMatch(Uri.tryParse(u)?.authority ?? '') && u.startsWith('http://')) u = '$u:5080';
    AppConfig.apiBaseUrl = u;
    ref.read(apiProvider).setBaseUrl(u);
    await ref.read(databaseProvider).setKv('api_base_url', u);
    if (!mounted) return;
    final ok = await runGuarded(context, () => ref.read(apiProvider).get('/health', auth: false));
    if (ok && mounted) showSnack(context, 'Connected to $u');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: _edit,
        icon: const Icon(Icons.dns_outlined, size: 18),
        label: Text('Server: ${AppConfig.apiBaseUrl}', overflow: TextOverflow.ellipsis),
      );
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _country = 'NP';
  bool _busy = false;

  Future<void> _submit() async {
    if (_password.text.length < 8) {
      showSnack(context, 'Password must be at least 8 characters.');
      return;
    }
    setState(() => _busy = true);
    await runGuarded(
        context,
        () => ref.read(sessionProvider.notifier).register(
              email: _email.text.trim(),
              password: _password.text,
              name: _name.text.trim(),
              country: _country,
            ));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(title: 'Create an account', children: [
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'Your name'), autofillHints: const [AutofillHints.name]),
        _gap,
        TextField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'E-mail'),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email]),
        _gap,
        TextField(
            controller: _password,
            decoration: const InputDecoration(labelText: 'Password', helperText: 'At least 8 characters'),
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword]),
        _gap,
        Text('Where do you deliver?', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [for (final e in AppConfig.countries.entries) ButtonSegment(value: e.key, label: Text(e.value))],
          selected: {_country},
          onSelectionChanged: (s) => setState(() => _country = s.first),
        ),
        _gap,
        FilledButton(onPressed: _busy ? null : _submit, child: Text(_busy ? 'Creating…' : 'Create account')),
        const SizedBox(height: 8),
        Text('We will e-mail you a code to confirm your address.', style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
      ]);
}

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    final ok = await runGuarded(context, () => ref.read(apiProvider).post('/v1/auth/forgot-password', auth: false, body: {'email': _email.text.trim()}));
    if (mounted) {
      setState(() {
      _busy = false;
      _sent = ok;
      });
    }
  }

  Future<void> _reset() async {
    setState(() => _busy = true);
    final ok = await runGuarded(
        context,
        () => ref.read(apiProvider).post('/v1/auth/reset-password',
            auth: false, body: {'email': _email.text.trim(), 'code': _code.text.trim(), 'newPassword': _password.text}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      showSnack(context, 'Password changed. Sign in with the new password.');
      context.go('/auth/login');
    }
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(title: 'Reset password', children: [
        TextField(controller: _email, decoration: const InputDecoration(labelText: 'E-mail'), keyboardType: TextInputType.emailAddress, enabled: !_sent),
        _gap,
        if (!_sent) FilledButton(onPressed: _busy ? null : _send, child: const Text('E-mail me a code')),
        if (_sent) ...[
          const Text('If an account uses this e-mail, a 6-digit code is on its way.'),
          _gap,
          TextField(controller: _code, decoration: const InputDecoration(labelText: '6-digit code'), keyboardType: TextInputType.number, maxLength: 6),
          TextField(controller: _password, decoration: const InputDecoration(labelText: 'New password'), obscureText: true),
          _gap,
          FilledButton(onPressed: _busy ? null : _reset, child: const Text('Set new password')),
        ],
      ]);
}

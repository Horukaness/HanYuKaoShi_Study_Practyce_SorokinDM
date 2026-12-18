import 'package:flutter/material.dart';

import 'account_repository.dart';
import 'account_scope.dart';
import 'api_client.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _server = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  bool _hidePassword = true;
  bool _initialized = false;
  String? _notice;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final session = AccountScope.of(context).session;
    _server.text =
        session?.server.toString() ??
        const String.fromEnvironment(
          'API_URL',
          defaultValue: 'https://localhost:7443',
        );
    _email.text = session?.profile.email ?? '';
  }

  @override
  void dispose() {
    for (final controller in [
      _server,
      _email,
      _password,
      _confirmation,
      _name,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(AccountRepository account) async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _notice = null;
    });
    try {
      final server = parseServerAddress(_server.text);
      if (_register) {
        await account.register(server, _email.text, _password.text, _name.text);
        if (!mounted) return;
        setState(() {
          _register = false;
          _notice =
              'Учётная запись создана. Войдите с указанной почтой и паролем.';
          _password.clear();
          _confirmation.clear();
        });
      } else {
        await account.login(server, _email.text, _password.text);
        if (mounted) Navigator.of(context).pop();
      }
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = AccountScope.of(context);
    return PopScope(
      canPop: !account.busy,
      child: Scaffold(
        appBar: AppBar(title: Text(_register ? 'Регистрация' : 'Вход')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: AutofillGroup(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _server,
                          enabled: !account.busy,
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Адрес сервера',
                            hintText: 'https://example.ru',
                          ),
                          validator: (value) {
                            try {
                              parseServerAddress(value ?? '');
                              return null;
                            } on ApiException catch (exception) {
                              return exception.message;
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _email,
                          enabled: !account.busy,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.username],
                          autocorrect: false,
                          decoration: const InputDecoration(labelText: 'Почта'),
                          validator: (value) {
                            final email = (value ?? '').trim();
                            if (email.length > 254 ||
                                !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                    .hasMatch(email)) {
                              return 'Укажите корректный адрес почты';
                            }
                            return null;
                          },
                        ),
                        if (_register) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _name,
                            enabled: !account.busy,
                            maxLength: 100,
                            autofillHints: const [AutofillHints.name],
                            decoration: const InputDecoration(labelText: 'Имя'),
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? 'Укажите имя'
                                : null,
                          ),
                        ],
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _password,
                          enabled: !account.busy,
                          obscureText: _hidePassword,
                          enableSuggestions: false,
                          autocorrect: false,
                          autofillHints: [
                            _register
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Пароль',
                            helperText: _register
                                ? 'От 12 до 128 символов'
                                : null,
                            suffixIcon: IconButton(
                              tooltip: _hidePassword
                                  ? 'Показать пароль'
                                  : 'Скрыть пароль',
                              onPressed: () => setState(
                                () => _hidePassword = !_hidePassword,
                              ),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if ((value ?? '').isEmpty) return 'Укажите пароль';
                            if (value!.length > 128 ||
                                (_register && value.length < 12)) {
                              return 'Пароль должен содержать от 12 до 128 символов';
                            }
                            return null;
                          },
                        ),
                        if (_register) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmation,
                            enabled: !account.busy,
                            obscureText: true,
                            enableSuggestions: false,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              labelText: 'Повторите пароль',
                            ),
                            validator: (value) => value != _password.text
                                ? 'Пароли не совпадают'
                                : null,
                          ),
                        ],
                        if (_notice != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(_notice!),
                          ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        if (account.busy) const LinearProgressIndicator(),
                        FilledButton(
                          onPressed: account.busy
                              ? null
                              : () => _submit(account),
                          child: Text(
                            _register ? 'Создать учётную запись' : 'Войти',
                          ),
                        ),
                        TextButton(
                          onPressed: account.busy
                              ? null
                              : () => setState(() {
                                  _register = !_register;
                                  _error = null;
                                  _notice = null;
                                  _password.clear();
                                  _confirmation.clear();
                                  _form.currentState?.reset();
                                }),
                          child: Text(
                            _register
                                ? 'Уже есть учётная запись'
                                : 'Зарегистрироваться',
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Гостевой прогресс и данные учётной записи хранятся отдельно на этом устройстве.',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

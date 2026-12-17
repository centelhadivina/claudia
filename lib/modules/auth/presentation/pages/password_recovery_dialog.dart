import 'package:flutter/material.dart';

import '../../domain/repositories/password_recovery.dart';

enum _Step { email, code, password }

class PasswordRecoveryDialog extends StatefulWidget {
  const PasswordRecoveryDialog({
    super.key,
    required this.createRecovery,
    required this.initialEmail,
  });

  final PasswordRecovery Function() createRecovery;
  final String initialEmail;

  @override
  State<PasswordRecoveryDialog> createState() => _PasswordRecoveryDialogState();
}

class _PasswordRecoveryDialogState extends State<PasswordRecoveryDialog> {
  late final _recovery = widget.createRecovery();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _form = GlobalKey<FormState>();
  var _step = _Step.email;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _recovery.dispose();
    for (final field in [_email, _code, _password, _confirmation]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim().toLowerCase();
    try {
      switch (_step) {
        case _Step.email:
          await _recovery.requestCode(email);
          _step = _Step.code;
        case _Step.code:
          await _recovery.verifyCode(email, _code.text.trim());
          _step = _Step.password;
        case _Step.password:
          await _recovery.changePassword(_password.text);
          if (mounted) Navigator.of(context).pop(email);
      }
    } catch (error) {
      _error = switch (error) {
        RecoveryError.rateLimit => 'Muitas tentativas. Aguarde alguns minutos.',
        RecoveryError.invalidCode =>
          'Código inválido ou expirado. Confira ou solicite outro.',
        RecoveryError.passwordRejected =>
          'Escolha uma senha mais forte e diferente da anterior.',
        _ =>
          'Não foi possível concluir. Tente novamente ou solicite outro código.',
      };
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Recuperar senha'),
        content: SizedBox(
          width: 360,
          child: Form(
            key: _form,
            child: Column(
              key: ValueKey(_step),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_step == _Step.email)
                  TextFormField(
                    controller: _email,
                    enabled: !_busy,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail cadastrado',
                    ),
                    validator: (value) =>
                        RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value!.trim())
                        ? null
                        : 'Informe um e-mail válido',
                  ),
                if (_step == _Step.email)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () {
                            if (!_form.currentState!.validate()) return;
                            setState(() {
                              _step = _Step.code;
                              _error = null;
                            });
                          },
                    child: const Text('Já tenho um código'),
                  ),
                if (_step == _Step.code) ...[
                  Text(
                    'Se houver uma conta para ${_email.text.trim()}, você receberá um código. Confira também o spam.',
                  ),
                  TextFormField(
                    controller: _code,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    decoration: const InputDecoration(
                      labelText: 'Código recebido',
                    ),
                    validator: (value) =>
                        RegExp(r'^\d+$').hasMatch(value!.trim())
                        ? null
                        : 'Informe o código numérico',
                  ),
                ],
                if (_step == _Step.password) ...[
                  TextFormField(
                    controller: _password,
                    enabled: !_busy,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Nova senha'),
                    validator: (value) =>
                        value!.trim().length < 6 || value.length > 128
                        ? 'Use de 6 a 128 caracteres'
                        : null,
                  ),
                  TextFormField(
                    controller: _confirmation,
                    enabled: !_busy,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirmar nova senha',
                    ),
                    validator: (value) => value == _password.text
                        ? null
                        : 'As senhas não coincidem',
                  ),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (_step == _Step.code)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _step = _Step.email;
                            _code.clear();
                            _error = null;
                          }),
                    child: const Text('Alterar e-mail ou reenviar'),
                  ),
                if (_busy) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(switch (_step) {
              _Step.email => 'Enviar código',
              _Step.code => 'Verificar código',
              _Step.password => 'Salvar senha',
            }),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/applicants_bloc.dart';
import 'package:messenger/main.dart';
import 'package:messenger/models/applicant.dart';
import 'package:messenger/navigation/navigation.dart';

class CreateContactDialog extends StatefulWidget {
  const CreateContactDialog({super.key});

  @override
  State<CreateContactDialog> createState() => _CreateContactDialogState();
}

class _CreateContactDialogState extends State<CreateContactDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _name.text.trim().isNotEmpty &&
      _email.text.trim().isNotEmpty &&
      _password.text.isNotEmpty;

  void _save() {
    if (!_canSave) return;
    final applicant = Applicant()
      ..name = _name.text.trim()
      ..email = _email.text.trim();
    context.read<ApplicantsBloc>().add(ApplicantAdded(applicant));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact added')),
    );
    navigation.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New contact'),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Password',
                helperText: 'Required to confirm',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              onSubmitted: (_) => _save(),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: navigation.pop, child: const Text('Cancel')),
        FilledButton(
          onPressed: _canSave ? _save : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
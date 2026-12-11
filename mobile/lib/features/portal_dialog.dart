import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PortalDialog extends StatefulWidget {
  const PortalDialog({super.key, required this.client});

  final SupabaseClient client;

  @override
  State<PortalDialog> createState() => _PortalDialogState();
}

class _PortalDialogState extends State<PortalDialog> {
  final code = TextEditingController();
  var busy = false;
  String? feedback;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    if (code.text.isEmpty) {
      setState(() => feedback = 'Veuillez entrer un code');
      return;
    }
    setState(() {
      busy = true;
      feedback = null;
    });
    String message;
    try {
      final result = await widget.client.functions.invoke(
        'ptc-portal',
        body: {'code': code.text},
      );
      message = result.data is Map && result.data['opened'] == true
          ? 'Portail ouvert'
          : 'Le portail n’a pas confirmé l’ouverture.';
    } on FunctionException catch (exception) {
      message = switch (exception.status) {
        401 || 403 => 'Accès refusé',
        429 => 'Veuillez patienter avant de réessayer.',
        _ => 'Service du portail indisponible.',
      };
    } catch (_) {
      message = 'Service du portail indisponible.';
    }
    if (!mounted) return;
    code.clear();
    setState(() {
      busy = false;
      feedback = message;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Accès Portail'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: code,
          enabled: !busy,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          obscureText: true,
          onSubmitted: (_) => submit(),
          decoration: const InputDecoration(labelText: 'Code d’accès'),
        ),
        if (feedback case final message?) ...[
          const SizedBox(height: 12),
          Text(message),
        ],
      ],
    ),
    actions: [
      TextButton(
        onPressed: busy ? null : () => Navigator.pop(context),
        child: const Text('Fermer'),
      ),
      FilledButton(
        onPressed: busy ? null : submit,
        child: Text(busy ? 'En cours…' : 'Valider'),
      ),
    ],
  );
}

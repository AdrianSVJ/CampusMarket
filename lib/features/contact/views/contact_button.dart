import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/whatsapp_contact.dart';

class ContactButton extends StatefulWidget {
  const ContactButton({required this.contact, super.key});
  final WhatsAppContact contact;
  @override
  State<ContactButton> createState() => _ContactButtonState();
}

class _ContactButtonState extends State<ContactButton> {
  bool busy = false;
  Future<void> open() async {
    setState(() => busy = true);
    var opened = false;
    try {
      opened = await launchUrl(
        widget.contact.uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    setState(() => busy = false);
    if (opened) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No se pudo abrir WhatsApp'),
        content: SelectableText(
          '${widget.contact.phone}\n\n${widget.contact.message}',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: widget.contact.phone),
              );
            },
            child: const Text('Copiar número'),
          ),
          TextButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: widget.contact.message),
              );
            },
            child: const Text('Copiar mensaje'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: busy ? null : open,
    icon: const Icon(Icons.chat_outlined),
    label: const Text('Contactar por WhatsApp'),
  );
}

import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactCard extends StatelessWidget {
final Contact contact;
final VoidCallback? onTap;
final VoidCallback? onEdit;
final VoidCallback? onDelete;

const ContactCard({
super.key,
required this.contact,
this.onTap,
this.onEdit,
this.onDelete,
});

String _initials(String name) {
final parts = name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .toList();
if (parts.isEmpty) return '?';
if (parts.length == 1) {
  return parts.first.substring(0, 1).toUpperCase();
}
return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
    .toUpperCase();
}

@override
Widget build(BuildContext context) {
final hasEmail = contact.email != null && contact.email!.trim().isNotEmpty;
final subtitleText = hasEmail
    ? '${contact.phone} • ${contact.email!.trim()}'
    : contact.phone;

return Card(
  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  child: ListTile(
    leading: CircleAvatar(
      child: Text(_initials(contact.name)),
    ),
    title: Text(contact.name),
    subtitle: Text(subtitleText),
    onTap: onTap,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: onEdit,
          tooltip: 'Edit',
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
          tooltip: 'Delete',
        ),
      ],
    ),
  ),
);
}
}



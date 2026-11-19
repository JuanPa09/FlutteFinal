import 'package:flutter/material.dart';

import '../../domain/entities/role.dart';
import '../../domain/validators/auth_validators.dart';

/// Selector de rol integrado al `Form` para validar que se elija uno (CA-1).
class RoleSelector extends FormField<Role> {
  RoleSelector({
    required ValueChanged<Role?> onChanged,
    bool enabled = true,
    super.key,
  }) : super(
         validator: AuthValidators.role,
         builder: (field) {
           final theme = Theme.of(field.context);
           return Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
               Text(
                 '¿Cómo usarás DocAgents?',
                 style: theme.textTheme.titleSmall,
               ),
               const SizedBox(height: 8),
               SegmentedButton<Role>(
                 emptySelectionAllowed: true,
                 showSelectedIcon: false,
                 segments: const [
                   ButtonSegment(
                     value: Role.consumer,
                     icon: Icon(Icons.person_outline),
                     label: Text('Consumidor'),
                   ),
                   ButtonSegment(
                     value: Role.admin,
                     icon: Icon(Icons.storefront_outlined),
                     label: Text('Administrador'),
                   ),
                 ],
                 selected: {if (field.value != null) field.value!},
                 onSelectionChanged: enabled
                     ? (selection) {
                         final role = selection.isEmpty
                             ? null
                             : selection.first;
                         field.didChange(role);
                         onChanged(role);
                       }
                     : null,
               ),
               if (field.hasError) ...[
                 const SizedBox(height: 6),
                 Padding(
                   padding: const EdgeInsets.only(left: 12),
                   child: Text(
                     field.errorText!,
                     style: theme.textTheme.bodySmall?.copyWith(
                       color: theme.colorScheme.error,
                     ),
                   ),
                 ),
               ],
             ],
           );
         },
       );
}

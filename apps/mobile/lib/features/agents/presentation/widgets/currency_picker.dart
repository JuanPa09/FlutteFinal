import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/agent_analysis.dart';

/// Lista de monedas soportadas (CA-21). Devuelve el código elegido o `null`.
Future<String?> showCurrencyPicker(BuildContext context, {String? current}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('Moneda de los precios'),
            ),
            for (final code in supportedCurrencies)
              ListTile(
                title: Text(code),
                subtitle: Text(_currencyName(code)),
                leading: Text(
                  NumberFormat.simpleCurrency(name: code).currencySymbol,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                trailing: code == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(context).pop(code),
              ),
          ],
        ),
      ),
    ),
  );
}

String _currencyName(String code) => switch (code) {
  'GTQ' => 'Quetzal guatemalteco',
  'USD' => 'Dólar estadounidense',
  'MXN' => 'Peso mexicano',
  'EUR' => 'Euro',
  'COP' => 'Peso colombiano',
  'PEN' => 'Sol peruano',
  'CLP' => 'Peso chileno',
  'ARS' => 'Peso argentino',
  'HNL' => 'Lempira hondureño',
  'CRC' => 'Colón costarricense',
  'NIO' => 'Córdoba nicaragüense',
  'DOP' => 'Peso dominicano',
  'BRL' => 'Real brasileño',
  'CAD' => 'Dólar canadiense',
  'GBP' => 'Libra esterlina',
  _ => code,
};

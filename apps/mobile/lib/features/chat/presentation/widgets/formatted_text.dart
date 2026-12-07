import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:markdown/markdown.dart' as md;

/// Formato básico de las respuestas (spec 006, CA-9): negritas, cursivas, listas, títulos
/// cortos y enlaces `http(s)`. Todo lo demás (código, tablas, HTML, imágenes) se muestra
/// como texto: nunca se cargan imágenes remotas ni se interpreta HTML.
class FormattedText extends StatefulWidget {
  const FormattedText(this.text, {this.onLinkTap, this.style, super.key});

  final String text;

  /// Se llama al tocar un enlace `http(s)`; quien la provee pide confirmación (CA-9).
  final ValueChanged<Uri>? onLinkTap;
  final TextStyle? style;

  @override
  State<FormattedText> createState() => _FormattedTextState();
}

class _FormattedTextState extends State<FormattedText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final theme = Theme.of(context);
    final base = widget.style ?? theme.textTheme.bodyLarge ?? const TextStyle();
    final nodes = md.Document(
      extensionSet: md.ExtensionSet.none,
      inlineSyntaxes: [md.AutolinkExtensionSyntax()],
      encodeHtml: false,
    ).parse(widget.text);
    final blocks = _Renderer(
      base: base,
      heading: base.copyWith(fontWeight: FontWeight.w700),
      linkColor: theme.colorScheme.primary,
      onLinkTap: widget.onLinkTap,
      recognizers: _recognizers,
    ).blocks(nodes, depth: 0);
    if (blocks.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          blocks[i],
        ],
      ],
    );
  }
}

class _Renderer {
  _Renderer({
    required this.base,
    required this.heading,
    required this.linkColor,
    required this.onLinkTap,
    required this.recognizers,
  });

  final TextStyle base;
  final TextStyle heading;
  final Color linkColor;
  final ValueChanged<Uri>? onLinkTap;
  final List<TapGestureRecognizer> recognizers;

  static const _headings = {'h1', 'h2', 'h3', 'h4', 'h5', 'h6'};

  /// Bloques de primer nivel (párrafos, títulos, listas…).
  List<Widget> blocks(List<md.Node> nodes, {required int depth}) {
    final result = <Widget>[];
    final inline = <md.Node>[];

    void flushInline() {
      if (inline.isEmpty) return;
      result.add(_paragraph(List.of(inline), base));
      inline.clear();
    }

    for (final node in nodes) {
      if (node is md.Element) {
        final tag = node.tag;
        if (tag == 'p' || tag == 'blockquote') {
          flushInline();
          if (tag == 'p') {
            result.add(_paragraph(node.children ?? const [], base));
          } else {
            result.addAll(blocks(node.children ?? const [], depth: depth));
          }
          continue;
        }
        if (_headings.contains(tag)) {
          flushInline();
          result.add(_paragraph(node.children ?? const [], heading));
          continue;
        }
        if (tag == 'ul' || tag == 'ol') {
          flushInline();
          result.add(_list(node, depth));
          continue;
        }
        if (tag == 'pre') {
          // Código: como texto, sin formato.
          flushInline();
          result.add(Text(node.textContent.trimRight(), style: base));
          continue;
        }
        if (tag == 'hr') {
          flushInline();
          continue;
        }
      }
      inline.add(node);
    }
    flushInline();
    return result;
  }

  Widget _list(md.Element list, int depth) {
    final ordered = list.tag == 'ol';
    final start = int.tryParse(list.attributes['start'] ?? '') ?? 1;
    final items = (list.children ?? const [])
        .whereType<md.Element>()
        .where((e) => e.tag == 'li')
        .toList();
    return Padding(
      padding: EdgeInsets.only(left: depth == 0 ? 4 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(ordered ? '${start + i}.' : '•', style: base),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: blocks(
                        items[i].children ?? const [],
                        depth: depth + 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _paragraph(List<md.Node> nodes, TextStyle style) =>
      Text.rich(TextSpan(style: style, children: _spans(nodes, style)));

  List<InlineSpan> _spans(List<md.Node> nodes, TextStyle style) => [
    for (final node in nodes) ..._span(node, style),
  ];

  List<InlineSpan> _span(md.Node node, TextStyle style) {
    if (node is md.Text) return [TextSpan(text: node.textContent)];
    if (node is! md.Element) return [TextSpan(text: node.textContent)];
    final children = node.children ?? const <md.Node>[];
    switch (node.tag) {
      case 'strong':
        final bold = style.copyWith(fontWeight: FontWeight.w700);
        return [TextSpan(style: bold, children: _spans(children, bold))];
      case 'em':
        final italic = style.copyWith(fontStyle: FontStyle.italic);
        return [TextSpan(style: italic, children: _spans(children, italic))];
      case 'br':
        return [const TextSpan(text: '\n')];
      case 'img':
        // Sin imágenes remotas: solo el texto alternativo.
        return [TextSpan(text: node.attributes['alt'] ?? '')];
      case 'a':
        return [_link(node, style)];
      default:
        // code, del y cualquier otro: como texto.
        return [TextSpan(text: node.textContent)];
    }
  }

  InlineSpan _link(md.Element node, TextStyle style) {
    final uri = Uri.tryParse(node.attributes['href'] ?? '');
    final label = node.textContent;
    final safe =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    if (!safe) return TextSpan(text: label);
    // CA-9: el enlace se ve completo (si el texto es distinto, se agrega la dirección).
    final full = uri.toString();
    final text = label == full || label == node.attributes['href']
        ? label
        : '$label ($full)';
    final recognizer = TapGestureRecognizer()
      ..onTap = onLinkTap == null ? null : () => onLinkTap!(uri);
    recognizers.add(recognizer);
    return TextSpan(
      text: text,
      recognizer: recognizer,
      style: style.copyWith(
        color: linkColor,
        decoration: TextDecoration.underline,
        decorationColor: linkColor,
      ),
    );
  }
}

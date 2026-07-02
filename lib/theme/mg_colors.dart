import 'package:flutter/material.dart';

/// Colores semánticos del diseño (claro/oscuro), expuestos como ThemeExtension
/// para usarlos en toda la app con `context.mg`.
@immutable
class MgColors extends ThemeExtension<MgColors> {
  final Color bg;
  final Color card;
  final Color card2;
  final Color text;
  final Color text2;
  final Color text3;
  final Color text4;
  final Color border;
  final Color border2;
  final Color input;
  final Color inputBorder;
  final Color rowAlt;
  final Color tableHead;
  final Color totalRow;
  final Color menu;
  final Color sk1;
  final Color sk2;
  final Color handle;
  final Color close;

  const MgColors({
    required this.bg,
    required this.card,
    required this.card2,
    required this.text,
    required this.text2,
    required this.text3,
    required this.text4,
    required this.border,
    required this.border2,
    required this.input,
    required this.inputBorder,
    required this.rowAlt,
    required this.tableHead,
    required this.totalRow,
    required this.menu,
    required this.sk1,
    required this.sk2,
    required this.handle,
    required this.close,
  });

  static const light = MgColors(
    bg: Color(0xFFFAFAFA),
    card: Color(0xFFFFFFFF),
    card2: Color(0xFFFFFFFF),
    text: Color(0xFF212121),
    text2: Color(0xFF757575),
    text3: Color(0xFF9E9E9E),
    text4: Color(0xFFBDBDBD),
    border: Color(0xFFEEEEEE),
    border2: Color(0xFFF0F0F0),
    input: Color(0xFFF5F5F5),
    inputBorder: Color(0xFFE0E0E0),
    rowAlt: Color(0xFFFAFAFA),
    tableHead: Color(0xFFF7F7F7),
    totalRow: Color(0xFFF2F2F2),
    menu: Color(0xFFFFFFFF),
    sk1: Color(0xFFEEEEEE),
    sk2: Color(0xFFF6F6F6),
    handle: Color(0xFFD0D0D0),
    close: Color(0xFFF3F3F3),
  );

  static const dark = MgColors(
    bg: Color(0xFF121212),
    card: Color(0xFF1E1E1E),
    card2: Color(0xFF1A1A1A),
    text: Color(0xFFECECEC),
    text2: Color(0xFFA8A8A8),
    text3: Color(0xFF8A8A8A),
    text4: Color(0xFF6A6A6A),
    border: Color(0xFF2C2C2C),
    border2: Color(0xFF262626),
    input: Color(0xFF2A2A2A),
    inputBorder: Color(0xFF3A3A3A),
    rowAlt: Color(0xFF242424),
    tableHead: Color(0xFF242424),
    totalRow: Color(0xFF262626),
    menu: Color(0xFF2A2A2A),
    sk1: Color(0xFF2A2A2A),
    sk2: Color(0xFF363636),
    handle: Color(0xFF444444),
    close: Color(0xFF2C2C2C),
  );

  @override
  MgColors copyWith({
    Color? bg,
    Color? card,
    Color? card2,
    Color? text,
    Color? text2,
    Color? text3,
    Color? text4,
    Color? border,
    Color? border2,
    Color? input,
    Color? inputBorder,
    Color? rowAlt,
    Color? tableHead,
    Color? totalRow,
    Color? menu,
    Color? sk1,
    Color? sk2,
    Color? handle,
    Color? close,
  }) {
    return MgColors(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      card2: card2 ?? this.card2,
      text: text ?? this.text,
      text2: text2 ?? this.text2,
      text3: text3 ?? this.text3,
      text4: text4 ?? this.text4,
      border: border ?? this.border,
      border2: border2 ?? this.border2,
      input: input ?? this.input,
      inputBorder: inputBorder ?? this.inputBorder,
      rowAlt: rowAlt ?? this.rowAlt,
      tableHead: tableHead ?? this.tableHead,
      totalRow: totalRow ?? this.totalRow,
      menu: menu ?? this.menu,
      sk1: sk1 ?? this.sk1,
      sk2: sk2 ?? this.sk2,
      handle: handle ?? this.handle,
      close: close ?? this.close,
    );
  }

  @override
  MgColors lerp(ThemeExtension<MgColors>? other, double t) {
    if (other is! MgColors) return this;
    return MgColors(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      card2: Color.lerp(card2, other.card2, t)!,
      text: Color.lerp(text, other.text, t)!,
      text2: Color.lerp(text2, other.text2, t)!,
      text3: Color.lerp(text3, other.text3, t)!,
      text4: Color.lerp(text4, other.text4, t)!,
      border: Color.lerp(border, other.border, t)!,
      border2: Color.lerp(border2, other.border2, t)!,
      input: Color.lerp(input, other.input, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      rowAlt: Color.lerp(rowAlt, other.rowAlt, t)!,
      tableHead: Color.lerp(tableHead, other.tableHead, t)!,
      totalRow: Color.lerp(totalRow, other.totalRow, t)!,
      menu: Color.lerp(menu, other.menu, t)!,
      sk1: Color.lerp(sk1, other.sk1, t)!,
      sk2: Color.lerp(sk2, other.sk2, t)!,
      handle: Color.lerp(handle, other.handle, t)!,
      close: Color.lerp(close, other.close, t)!,
    );
  }
}

/// Acceso rápido a los colores del diseño: `context.mg.text2`, etc.
extension MgColorsContext on BuildContext {
  MgColors get mg => Theme.of(this).extension<MgColors>()!;
}

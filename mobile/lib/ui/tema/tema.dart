import 'package:flutter/material.dart';
import 'tokens.dart';

// Construye el tema completo de la app a partir de los colores y medidas de tokens.dart.
// Ninguna pantalla debería escribir colores a mano: todo sale de aquí.
ThemeData construirTema(Brightness brillo) {
  final oscuro = brillo == Brightness.dark;
  final c = oscuro ? AgroColores.oscuro : AgroColores.claro;
  final base = ThemeData(brightness: brillo, useMaterial3: true);

  final esquema = ColorScheme.fromSeed(
    seedColor: const Color(0xFF15803D),
    brightness: brillo,
  ).copyWith(
    primary: c.verde,
    onPrimary: c.sobreVerde,
    primaryContainer: oscuro ? const Color(0xFF1D3A29) : const Color(0xFFDCEFE2),
    onPrimaryContainer: c.tinta,
    surface: c.tarjeta,
    onSurface: c.tinta,
    onSurfaceVariant: c.suave,
    error: c.malo,
    onError: Colors.white,
    errorContainer: Color.alphaBlend(c.malo.withAlpha(36), c.tarjeta),
    onErrorContainer: c.malo,
    outline: c.suave,
    outlineVariant: c.borde,
    surfaceContainerHighest: c.panel,
  );

  // Tamaños de letra: nada por debajo de 12 para que se lea bien en el teléfono.
  final textos = base.textTheme.apply(bodyColor: c.tinta, displayColor: c.tinta).copyWith(
        headlineLarge: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: c.tinta),
        headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: c.tinta),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.tinta),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.tinta),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.tinta),
        bodyLarge: TextStyle(fontSize: 15, color: c.tinta),
        bodyMedium: TextStyle(fontSize: 14, color: c.tinta),
        bodySmall: TextStyle(fontSize: 12.5, color: c.suave),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.tinta),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.tinta),
        labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.suave),
      );

  OutlineInputBorder borde(Color color, [double ancho = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radios.medio),
        borderSide: BorderSide(color: color, width: ancho),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: esquema,
    scaffoldBackgroundColor: c.fondo,
    textTheme: textos,
    extensions: [c],
    appBarTheme: AppBarTheme(
      backgroundColor: oscuro ? const Color(0xFF0F3A22) : const Color(0xFF166534),
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: c.tarjeta,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radios.grande),
        side: BorderSide(color: c.borde),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.panel,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: TextStyle(color: c.suave),
      hintStyle: TextStyle(color: c.suave),
      errorStyle: TextStyle(color: c.malo, fontSize: 12),
      border: borde(Colors.transparent),
      enabledBorder: borde(Colors.transparent),
      focusedBorder: borde(c.verde, 1.5),
      errorBorder: borde(c.malo, 1.5),
      focusedErrorBorder: borde(c.malo, 1.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.ambarOscuro,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.medio)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.verde,
        minimumSize: const Size(0, 48),
        side: BorderSide(color: c.verde.withAlpha(110)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.medio)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.verde,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.ambarOscuro,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.panel,
      selectedColor: c.verde.withAlpha(46),
      checkmarkColor: c.verde,
      labelStyle: TextStyle(color: c.tinta, fontSize: 13, fontWeight: FontWeight.w600),
      side: BorderSide(color: c.borde),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.chico)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.tarjeta,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.suave.withAlpha(90),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radios.hoja)),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.borde, space: 1, thickness: 1),
    listTileTheme: ListTileThemeData(iconColor: c.verde, textColor: c.tinta),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.verde),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.medio)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}

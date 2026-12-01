import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tema/tokens.dart';

// Campo de texto con la etiqueta arriba y el error debajo (el campo tiembla cuando aparece un error).
class CampoAgro extends StatefulWidget {
  final String etiqueta;
  final TextEditingController? controller;
  final String? error;
  final String? hint;
  final String? ayuda;
  final TextInputType? teclado;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final TextCapitalization mayusculas;
  final Widget? sufijo;
  final bool habilitado;

  const CampoAgro({
    super.key,
    required this.etiqueta,
    this.controller,
    this.error,
    this.hint,
    this.ayuda,
    this.teclado,
    this.maxLength,
    this.onChanged,
    this.mayusculas = TextCapitalization.none,
    this.sufijo,
    this.habilitado = true,
  });

  @override
  State<CampoAgro> createState() => _CampoAgroState();
}

// Controla el temblor del campo cuando aparece un error.
class _CampoAgroState extends State<CampoAgro> with SingleTickerProviderStateMixin {
  late final AnimationController _temblor =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 380));

  @override
  void didUpdateWidget(covariant CampoAgro viejo) {
    super.didUpdateWidget(viejo);
    final apareceError = widget.error != null && widget.error != viejo.error;
    if (apareceError && !context.sinAnimaciones) {
      _temblor.forward(from: 0);
      HapticFeedback.selectionClick();
    }
  }

  @override
  void dispose() {
    _temblor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.agro;
    final hayError = widget.error != null;
    final bordeError = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radios.medio),
      borderSide: BorderSide(color: c.malo, width: 1.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.etiqueta,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.suave)),
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: _temblor,
          builder: (context, hijo) {
            final t = _temblor.value;
            final desplazamiento = math.sin(t * math.pi * 4) * 6 * (1 - t);
            return Transform.translate(offset: Offset(desplazamiento, 0), child: hijo);
          },
          child: TextField(
            controller: widget.controller,
            enabled: widget.habilitado,
            keyboardType: widget.teclado,
            maxLength: widget.maxLength,
            onChanged: widget.onChanged,
            textCapitalization: widget.mayusculas,
            decoration: InputDecoration(
              hintText: widget.hint,
              counterText: '',
              suffixIcon: widget.sufijo,
              enabledBorder: hayError ? bordeError : null,
              focusedBorder: hayError ? bordeError : null,
            ),
          ),
        ),
        AnimatedSize(
          duration: Mov.rapido,
          curve: Mov.curva,
          alignment: Alignment.topLeft,
          child: hayError
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline_rounded, size: 16, color: c.malo),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(widget.error!, style: TextStyle(fontSize: 12.5, color: c.malo)),
                      ),
                    ],
                  ),
                )
              : widget.ayuda != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(widget.ayuda!, style: TextStyle(fontSize: 12.5, color: c.suave)),
                    )
                  : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

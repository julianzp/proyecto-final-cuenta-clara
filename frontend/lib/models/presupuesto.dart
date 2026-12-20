import 'pago.dart';

// Límite mensual de una categoría y lo que suman sus pagos en ese mes.
class Presupuesto {
  final CategoriaPago categoria;
  final int? limite; // null = el usuario todavía no lo ha definido.
  final int gastado;

  const Presupuesto({
    required this.categoria,
    required this.limite,
    required this.gastado,
  });

  factory Presupuesto.fromJson(Map<String, dynamic> json) => Presupuesto(
    categoria: CategoriaPago.values.byName(json['categoria'] as String),
    limite: json['limite'] as int?,
    gastado: (json['gastado'] as num).toInt(),
  );

  // Proporción usada: 0.5 = la mitad, más de 1 = se pasó del límite.
  double get proporcion => limite == null ? 0 : gastado / limite!;

  bool get excedido => limite != null && gastado > limite!;
}

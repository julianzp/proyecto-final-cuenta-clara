import '../utils/formato.dart';

// Modelo de dominio: representa una obligación o factura del hogar.
// No contiene widgets; solo datos y reglas relacionadas con el pago.
enum CategoriaPago {
  vivienda('Vivienda'),
  servicios('Servicios'),
  transporte('Transporte'),
  educacion('Educación'),
  otros('Otros');

  final String etiqueta;
  const CategoriaPago(this.etiqueta);
}

// Estado que ve el usuario. Se calcula con la fecha, no se guarda.
enum EstadoPago {
  pagado('Pagado'),
  vencido('Vencido'),
  venceHoy('Vence hoy'),
  pendiente('Pendiente');

  final String etiqueta;
  const EstadoPago(this.etiqueta);
}

class Pago {
  final String? id; // null = todavía no se guarda; lo genera PostgreSQL.
  final String concepto;
  final CategoriaPago categoria;
  final int monto; // Pesos colombianos; entero para evitar decimales.
  final DateTime fechaVencimiento;
  final bool pagado;
  final String nota;

  const Pago({
    this.id,
    required this.concepto,
    required this.categoria,
    required this.monto,
    required this.fechaVencimiento,
    required this.pagado,
    required this.nota,
  });

  // JSON de la API -> objeto Dart.
  factory Pago.fromJson(Map<String, dynamic> json) => Pago(
    id: json['id'] as String,
    concepto: json['concepto'] as String,
    categoria: CategoriaPago.values.byName(json['categoria'] as String),
    monto: json['monto'] as int,
    fechaVencimiento: DateTime.parse(json['fechaVencimiento'] as String),
    pagado: json['pagado'] as bool,
    nota: json['nota'] as String,
  );

  // Objeto Dart -> JSON. El id no va aquí: viaja en la URL.
  Map<String, dynamic> toJson() => {
    'concepto': concepto,
    'categoria': categoria.name,
    'monto': monto,
    'fechaVencimiento': fechaParaApi(fechaVencimiento),
    'pagado': pagado,
    'nota': nota,
  };

  EstadoPago get estado {
    if (pagado) return EstadoPago.pagado;
    final hoy = soloFecha(DateTime.now());
    final vencimiento = soloFecha(fechaVencimiento);
    if (vencimiento.isBefore(hoy)) return EstadoPago.vencido;
    if (vencimiento.isAtSameMomentAs(hoy)) return EstadoPago.venceHoy;
    return EstadoPago.pendiente;
  }

  // Crear una versión actualizada sin modificar el objeto anterior.
  Pago copyWith({
    String? concepto,
    CategoriaPago? categoria,
    int? monto,
    DateTime? fechaVencimiento,
    bool? pagado,
    String? nota,
  }) {
    return Pago(
      id: id, // El identificador no cambia durante una edición.
      concepto: concepto ?? this.concepto,
      categoria: categoria ?? this.categoria,
      monto: monto ?? this.monto,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      pagado: pagado ?? this.pagado,
      nota: nota ?? this.nota,
    );
  }
}

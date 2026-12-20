class Usuario {
  final String id;
  final String nombre;
  final String correo;

  const Usuario({required this.id, required this.nombre, required this.correo});

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
    id: json['id'] as String,
    nombre: json['nombre'] as String,
    correo: json['correo'] as String,
  );
}

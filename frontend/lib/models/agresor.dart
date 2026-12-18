
class Agresor {
  final bool identificado;
  final String? nombre;
  final String? apellidoPaterno;
  final String? apellidoMaterno;
  final String? relacion;
  final String? antecedentes;
  final String? fotografia;

  const Agresor({
    required this.identificado,
    this.nombre,
    this.apellidoPaterno,
    this.apellidoMaterno,
    this.relacion,
    this.antecedentes,
    this.fotografia,
  });

  Map<String, dynamic> toMap() {
    return {
      'identificado': identificado,
      'nombre': nombre,
      'apellido_paterno': apellidoPaterno,
      'apellido_materno': apellidoMaterno,
      'relacion': relacion,
      'antecedentes': antecedentes,
      'fotografia': fotografia,
    };
  }

  factory Agresor.fromMap(Map<String, dynamic> map) {
    return Agresor(
      identificado: map['identificado'] ?? false,
      nombre: map['nombre'],
      apellidoPaterno: map['apellido_paterno'],
      apellidoMaterno: map['apellido_materno'],
      relacion: map['relacion'],
      antecedentes: map['antecedentes'],
      fotografia: map['fotografia'],
    );
  }
}

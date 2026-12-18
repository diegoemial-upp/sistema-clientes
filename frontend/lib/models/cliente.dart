
class Cliente {
  final String nombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String telefono;
  final String senasParticulares;
  final String? fotografia;

  const Cliente({
    required this.nombre,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    required this.telefono,
    this.senasParticulares = '',
    this.fotografia,
  });

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido_paterno': apellidoPaterno,
      'apellido_materno': apellidoMaterno,
      'telefono': telefono,
      'senas_particulares': senasParticulares,
      'fotografia': fotografia,
    };
  }

  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      nombre: map['nombre'] ?? '',
      apellidoPaterno: map['apellido_paterno'] ?? '',
      apellidoMaterno: map['apellido_materno'] ?? '',
      telefono: map['telefono'] ?? '',
      senasParticulares: map['senas_particulares'] ?? '',
      fotografia: map['fotografia'],
    );
  }
}


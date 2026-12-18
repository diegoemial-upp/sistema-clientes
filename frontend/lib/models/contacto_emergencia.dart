
class ContactoEmergencia {
  final String nombre;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String telefono;

  const ContactoEmergencia({
    required this.nombre,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    required this.telefono,
  });

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido_paterno': apellidoPaterno,
      'apellido_materno': apellidoMaterno,
      'telefono': telefono,
    };
  }

  factory ContactoEmergencia.fromMap(Map<String, dynamic> map) {
    return ContactoEmergencia(
      nombre: map['nombre'] ?? '',
      apellidoPaterno: map['apellido_paterno'] ?? '',
      apellidoMaterno: map['apellido_materno'] ?? '',
      telefono: map['telefono'] ?? '',
    );
  }
}

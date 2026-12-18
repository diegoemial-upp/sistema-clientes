
class Domicilio {
  final String privada;
  final String numeroCasa;
  final String codigoPostal;

  const Domicilio({
    required this.privada,
    required this.numeroCasa,
    required this.codigoPostal,
  });

  Map<String, dynamic> toMap() {
    return {
      'privada': privada,
      'numero_casa': numeroCasa,
      'codigo_postal': codigoPostal,
    };
  }

  factory Domicilio.fromMap(Map<String, dynamic> map) {
    return Domicilio(
      privada: map['privada'] ?? '',
      numeroCasa: map['numero_casa'] ?? '',
      codigoPostal: map['codigo_postal'] ?? '',
    );
  }
}


import 'cliente.dart';
import 'contacto_emergencia.dart';
import 'agresor.dart';
import 'domicilio.dart';

class Configuracion {
  final Cliente cliente;
  final ContactoEmergencia? contactoEmergencia;
  final Domicilio domicilio;
  final Agresor agresor;
  final bool configuracionCompleta;

  const Configuracion({
    required this.cliente,
    this.contactoEmergencia,
    required this.domicilio,
    required this.agresor,
    this.configuracionCompleta = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'cliente': cliente.toMap(),
      'contacto_emergencia': contactoEmergencia?.toMap(),
      'domicilio': domicilio.toMap(),
      'agresor': agresor.toMap(),
      'configuracion_completa': configuracionCompleta,
    };
  }

  factory Configuracion.fromMap(Map<String, dynamic> map) {
    return Configuracion(
      cliente: Cliente.fromMap(
        Map<String, dynamic>.from(map['cliente'] ?? {}),
      ),
      contactoEmergencia: map['contacto_emergencia'] == null
          ? null
          : ContactoEmergencia.fromMap(
              Map<String, dynamic>.from(map['contacto_emergencia']),
            ),
      domicilio: Domicilio.fromMap(
        Map<String, dynamic>.from(map['domicilio'] ?? {}),
      ),
      agresor: Agresor.fromMap(
        Map<String, dynamic>.from(map['agresor'] ?? {}),
      ),
      configuracionCompleta: map['configuracion_completa'] ?? false,
    );
  }
}

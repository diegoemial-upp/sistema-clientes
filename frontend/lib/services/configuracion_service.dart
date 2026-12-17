
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ConfiguracionService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _keyConfiguracionCompleta =
      'configuracion_completada';

static Future<void> guardarConfiguracion({
  required String nombrePersona,
  String fotoPersonaPath = '',
  required String telefono,
  String contactoEmergencia = '',
  String telefonoEmergencia = '',
  required String privada,
  required String numeroCasa,
  required String codigoPostal,
  required String nombreAgresor,
  required String relacionAgresor,
  String antecedentesAgresor = '',
  String fotoAgresorPath = '',
}) async {
    await _storage.write(
      key: 'nombre_persona',
      value: nombrePersona,
    );
    await _storage.write(key: 'telefono', value: telefono);
    await _storage.write(
      key: 'contacto_emergencia',
      value: contactoEmergencia,
    );
    await _storage.write(
      key: 'telefono_emergencia',
      value: telefonoEmergencia,
    );
    await _storage.write(key: 'privada', value: privada);
    await _storage.write(
      key: 'numero_casa',
      value: numeroCasa,
    );
    await _storage.write(
      key: 'codigo_postal',
      value: codigoPostal,
    );
    await _storage.write(
      key: 'nombre_agresor',
      value: nombreAgresor,
    );
    await _storage.write(
      key: 'relacion_agresor',
      value: relacionAgresor,
    );
    await _storage.write(
      key: 'antecedentes_agresor',
      value: antecedentesAgresor,
    );
    await _storage.write(
      key: 'foto_agresor_path',
      value: fotoAgresorPath,
    );

    await _storage.write(
      key: _keyConfiguracionCompleta,
      value: 'true',
    );

    await _storage.write(
  key: 'nombre_persona',
  value: nombrePersona,
);

await _storage.write(
  key: 'foto_persona_path',
  value: fotoPersonaPath,
);

  }

  static Future<bool> configuracionCompleta() async {
    final resultado = await _storage.read(
      key: _keyConfiguracionCompleta,
    );

    return resultado == 'true';
  }

  static Future<String?> obtenerDato(String clave) async {
    return _storage.read(key: clave);
  }

  static Future<void> actualizarDato({
    required String clave,
    required String valor,
  }) async {
    await _storage.write(
      key: clave,
      value: valor,
    );
  }
}

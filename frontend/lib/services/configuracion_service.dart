
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/cliente.dart';
import '../models/contacto_emergencia.dart';
import '../models/agresor.dart';
import '../models/domicilio.dart';
import '../models/configuracion.dart';

class ConfiguracionService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _keyConfiguracionCompleta =
      'configuracion_completada';

  static const String _keyConfiguracion =
      'configuracion_json';

  // Guardar toda la configuración.
  static Future<void> guardarConfiguracion({
    required String nombrePersona,
    String apellidoPaternoPersona = '',
    String apellidoMaternoPersona = '',
    String fotoPersonaPath = '',
    required String telefono,
    String senasParticulares = '',

    String contactoEmergencia = '',
    String apellidoPaternoEmergencia = '',
    String apellidoMaternoEmergencia = '',
    String telefonoEmergencia = '',

    required String privada,
    required String numeroCasa,
    required String codigoPostal,

    String nombreAgresor = '',
    String apellidoPaternoAgresor = '',
    String apellidoMaternoAgresor = '',
    String relacionAgresor = '',
    String antecedentesAgresor = '',
    String fotoAgresorPath = '',
    bool? agresorIdentificado,
  }) async {
    final bool tieneAgresor = agresorIdentificado ??
        (nombreAgresor.trim().isNotEmpty ||
            relacionAgresor.trim().isNotEmpty);

    final cliente = Cliente(
      nombre: nombrePersona,
      apellidoPaterno: apellidoPaternoPersona,
      apellidoMaterno: apellidoMaternoPersona,
      telefono: telefono,
      senasParticulares: senasParticulares,
      fotografia: fotoPersonaPath.isEmpty
          ? null
          : fotoPersonaPath,
    );

    ContactoEmergencia? contacto;

    if (contactoEmergencia.trim().isNotEmpty &&
        telefonoEmergencia.trim().isNotEmpty) {
      contacto = ContactoEmergencia(
        nombre: contactoEmergencia,
        apellidoPaterno: apellidoPaternoEmergencia,
        apellidoMaterno: apellidoMaternoEmergencia,
        telefono: telefonoEmergencia,
      );
    }

    final domicilio = Domicilio(
      privada: privada,
      numeroCasa: numeroCasa,
      codigoPostal: codigoPostal,
    );

    final agresor = Agresor(
      identificado: tieneAgresor,
      nombre: tieneAgresor ? nombreAgresor : null,
      apellidoPaterno:
          tieneAgresor ? apellidoPaternoAgresor : null,
      apellidoMaterno:
          tieneAgresor ? apellidoMaternoAgresor : null,
      relacion: tieneAgresor ? relacionAgresor : null,
      antecedentes:
          tieneAgresor ? antecedentesAgresor : null,
      fotografia: tieneAgresor && fotoAgresorPath.isNotEmpty
          ? fotoAgresorPath
          : null,
    );

    final configuracion = Configuracion(
      cliente: cliente,
      contactoEmergencia: contacto,
      domicilio: domicilio,
      agresor: agresor,
      configuracionCompleta: true,
    );

    // Guardar el objeto completo como JSON.
    final jsonConfiguracion =
        jsonEncode(configuracion.toMap());

    await _storage.write(
      key: _keyConfiguracion,
      value: jsonConfiguracion,
    );

    // Mantener las claves anteriores para las pantallas actuales.
    await _storage.write(
      key: 'nombre_persona',
      value: nombrePersona,
    );

    await _storage.write(
      key: 'apellido_paterno_persona',
      value: apellidoPaternoPersona,
    );

    await _storage.write(
      key: 'apellido_materno_persona',
      value: apellidoMaternoPersona,
    );

    await _storage.write(
      key: 'foto_persona_path',
      value: fotoPersonaPath,
    );

    await _storage.write(
      key: 'telefono',
      value: telefono,
    );

    await _storage.write(
      key: 'senas_particulares',
      value: senasParticulares,
    );

    await _storage.write(
      key: 'contacto_emergencia',
      value: contactoEmergencia,
    );

    await _storage.write(
      key: 'apellido_paterno_emergencia',
      value: apellidoPaternoEmergencia,
    );

    await _storage.write(
      key: 'apellido_materno_emergencia',
      value: apellidoMaternoEmergencia,
    );

    await _storage.write(
      key: 'telefono_emergencia',
      value: telefonoEmergencia,
    );

    await _storage.write(
      key: 'privada',
      value: privada,
    );

    await _storage.write(
      key: 'numero_casa',
      value: numeroCasa,
    );

    await _storage.write(
      key: 'codigo_postal',
      value: codigoPostal,
    );

    await _storage.write(
      key: 'agresor_identificado',
      value: tieneAgresor.toString(),
    );

    await _storage.write(
      key: 'nombre_agresor',
      value: nombreAgresor,
    );

    await _storage.write(
      key: 'apellido_paterno_agresor',
      value: apellidoPaternoAgresor,
    );

    await _storage.write(
      key: 'apellido_materno_agresor',
      value: apellidoMaternoAgresor,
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
  }

  // Recuperar toda la configuración.
  static Future<Configuracion?> obtenerConfiguracion() async {
    final contenido = await _storage.read(
      key: _keyConfiguracion,
    );

    if (contenido == null || contenido.isEmpty) {
      return null;
    }

    try {
      final Map<String, dynamic> datos =
          jsonDecode(contenido);

      return Configuracion.fromMap(datos);
    } catch (e) {
      return null;
    }
  }

  // Comprobar si el registro inicial ya se completó.
  static Future<bool> configuracionCompleta() async {
    final resultado = await _storage.read(
      key: _keyConfiguracionCompleta,
    );

    return resultado == 'true';
  }

  // Recuperar un dato individual.
  static Future<String?> obtenerDato(String clave) async {
    return _storage.read(key: clave);
  }

  // Actualizar un dato individual.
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

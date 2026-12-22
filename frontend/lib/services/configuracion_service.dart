import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/cliente.dart';
import '../models/contacto_emergencia.dart';
import '../models/agresor.dart';
import '../models/domicilio.dart';
import '../models/configuracion.dart';

class ConfiguracionService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _keyConfiguracionCompleta =
      'configuracion_completada';

  static const String _keyConfiguracion = 'configuracion_json';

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
            apellidoPaternoAgresor.trim().isNotEmpty ||
            apellidoMaternoAgresor.trim().isNotEmpty ||
            relacionAgresor.trim().isNotEmpty ||
            antecedentesAgresor.trim().isNotEmpty ||
            fotoAgresorPath.trim().isNotEmpty);

    final cliente = Cliente(
      nombre: nombrePersona,
      apellidoPaterno: apellidoPaternoPersona,
      apellidoMaterno: apellidoMaternoPersona,
      telefono: telefono,
      senasParticulares: senasParticulares,
      fotografia:
          fotoPersonaPath.isEmpty ? null : fotoPersonaPath,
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
      nombre: tieneAgresor ? _valorONull(nombreAgresor) : null,
      apellidoPaterno:
          tieneAgresor ? _valorONull(apellidoPaternoAgresor) : null,
      apellidoMaterno:
          tieneAgresor ? _valorONull(apellidoMaternoAgresor) : null,
      relacion: tieneAgresor ? _valorONull(relacionAgresor) : null,
      antecedentes:
          tieneAgresor ? _valorONull(antecedentesAgresor) : null,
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

    await _storage.write(
      key: _keyConfiguracion,
      value: jsonEncode(configuracion.toMap()),
    );

    final valores = <String, String>{
      'nombre_persona': nombrePersona,
      'apellido_paterno_persona': apellidoPaternoPersona,
      'apellido_materno_persona': apellidoMaternoPersona,
      'foto_persona_path': fotoPersonaPath,
      'telefono': telefono,
      'senas_particulares': senasParticulares,
      'contacto_emergencia': contactoEmergencia,
      'apellido_paterno_emergencia': apellidoPaternoEmergencia,
      'apellido_materno_emergencia': apellidoMaternoEmergencia,
      'telefono_emergencia': telefonoEmergencia,
      'privada': privada,
      'numero_casa': numeroCasa,
      'codigo_postal': codigoPostal,
      'agresor_identificado': tieneAgresor.toString(),
      'nombre_agresor': tieneAgresor ? nombreAgresor : '',
      'apellido_paterno_agresor':
          tieneAgresor ? apellidoPaternoAgresor : '',
      'apellido_materno_agresor':
          tieneAgresor ? apellidoMaternoAgresor : '',
      'relacion_agresor': tieneAgresor ? relacionAgresor : '',
      'antecedentes_agresor':
          tieneAgresor ? antecedentesAgresor : '',
      'foto_agresor_path':
          tieneAgresor ? fotoAgresorPath : '',
      _keyConfiguracionCompleta: 'true',
    };

    for (final entrada in valores.entries) {
      await _storage.write(
        key: entrada.key,
        value: entrada.value,
      );
    }
  }
static Future<void> actualizarCuenta({
  required String nombre,
  required String apellidoPaterno,
  required String apellidoMaterno,
  required String telefono,
  required String senasParticulares,
  required String fotoPath,
  required String nombreEmergencia,
  required String apellidoPaternoEmergencia,
  required String apellidoMaternoEmergencia,
  required String telefonoEmergencia,
}) async {
  final cliente = Cliente(
    nombre: nombre,
    apellidoPaterno: apellidoPaterno,
    apellidoMaterno: apellidoMaterno,
    telefono: telefono,
    senasParticulares: senasParticulares,
    fotografia: fotoPath.isEmpty ? null : fotoPath,
  );

  final hayContacto = nombreEmergencia.trim().isNotEmpty ||
      apellidoPaternoEmergencia.trim().isNotEmpty ||
      apellidoMaternoEmergencia.trim().isNotEmpty ||
      telefonoEmergencia.trim().isNotEmpty;

  final ContactoEmergencia? contacto = hayContacto
      ? ContactoEmergencia(
          nombre: nombreEmergencia,
          apellidoPaterno: apellidoPaternoEmergencia,
          apellidoMaterno: apellidoMaternoEmergencia,
          telefono: telefonoEmergencia,
        )
      : null;

  final contenido = await _storage.read(key: _keyConfiguracion);

  if (contenido != null && contenido.isNotEmpty) {
    final dynamic datos = jsonDecode(contenido);

    if (datos is Map<String, dynamic>) {
      datos['cliente'] = cliente.toMap();
      datos['contactoEmergencia'] = contacto?.toMap();

      await _storage.write(
        key: _keyConfiguracion,
        value: jsonEncode(datos),
      );
    }
  }

  final valores = <String, String>{
    'nombre_persona': nombre,
    'apellido_paterno_persona': apellidoPaterno,
    'apellido_materno_persona': apellidoMaterno,
    'telefono': telefono,
    'senas_particulares': senasParticulares,
    'foto_persona_path': fotoPath,
    'contacto_emergencia': nombreEmergencia,
    'apellido_paterno_emergencia': apellidoPaternoEmergencia,
    'apellido_materno_emergencia': apellidoMaternoEmergencia,
    'telefono_emergencia': telefonoEmergencia,
  };

  for (final entrada in valores.entries) {
    await _storage.write(
      key: entrada.key,
      value: entrada.value,
    );
  }
}
  // Actualizar el agresor sin perder los demás datos del JSON.
  static Future<void> actualizarAgresor({
    required bool identificado,
    required String nombre,
    required String apellidoPaterno,
    required String apellidoMaterno,
    required String relacion,
    required String antecedentes,
    required String fotoPath,
  }) async {
    final agresor = Agresor(
      identificado: identificado,
      nombre: identificado ? _valorONull(nombre) : null,
      apellidoPaterno:
          identificado ? _valorONull(apellidoPaterno) : null,
      apellidoMaterno:
          identificado ? _valorONull(apellidoMaterno) : null,
      relacion: identificado ? _valorONull(relacion) : null,
      antecedentes: identificado ? _valorONull(antecedentes) : null,
      fotografia:
          identificado && fotoPath.isNotEmpty ? fotoPath : null,
    );

    final contenido = await _storage.read(
      key: _keyConfiguracion,
    );

    if (contenido != null && contenido.isNotEmpty) {
      final dynamic decodificado = jsonDecode(contenido);

      if (decodificado is Map<String, dynamic>) {
        decodificado['agresor'] = agresor.toMap();

        await _storage.write(
          key: _keyConfiguracion,
          value: jsonEncode(decodificado),
        );
      }
    }

    final valores = <String, String>{
      'agresor_identificado': identificado.toString(),
      'nombre_agresor': identificado ? nombre : '',
      'apellido_paterno_agresor':
          identificado ? apellidoPaterno : '',
      'apellido_materno_agresor':
          identificado ? apellidoMaterno : '',
      'relacion_agresor': identificado ? relacion : '',
      'antecedentes_agresor':
          identificado ? antecedentes : '',
      'foto_agresor_path': identificado ? fotoPath : '',
    };

    for (final entrada in valores.entries) {
      await _storage.write(
        key: entrada.key,
        value: entrada.value,
      );
    }
  }

  static String? _valorONull(String valor) {
    final limpio = valor.trim();
    return limpio.isEmpty ? null : limpio;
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
      final Map<String, dynamic> datos = jsonDecode(contenido);
      return Configuracion.fromMap(datos);
    } catch (_) {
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

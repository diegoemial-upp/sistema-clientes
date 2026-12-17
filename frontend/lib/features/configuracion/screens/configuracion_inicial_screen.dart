import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../clientes/screens/clientes_screen.dart';
import '../../../services/configuracion_service.dart';

class ConfiguracionInicialScreen extends StatefulWidget {
  const ConfiguracionInicialScreen({super.key});

  @override
  State<ConfiguracionInicialScreen> createState() =>
      _ConfiguracionInicialScreenState();
}

class _ConfiguracionInicialScreenState
    extends State<ConfiguracionInicialScreen> {
  static const Color navy = Color(0xFF0A1928);
  static const Color red = Color(0xFFE53935);

  final nombrePersonaController = TextEditingController();
  final telefonoController = TextEditingController();
  final contactoController = TextEditingController();
  final telefonoEmergenciaController = TextEditingController();

  final privadaController = TextEditingController();
  final casaController = TextEditingController();
  final codigoPostalController = TextEditingController();

  final agresorController = TextEditingController();
  final antecedentesController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  String? relacionSeleccionada;

  // Fotografía de la persona usuaria.
  String fotoPersonaPath = '';
  Uint8List? fotoPersonaBytes;

  // Fotografía del agresor.
  String fotoAgresorPath = '';
  Uint8List? fotoAgresorBytes;

  int selectedSection = 0;
  bool isSaving = false;

  final List<String> relaciones = [
    'Familiar',
    'Pareja',
    'Hijo/a',
    'Otro',
  ];

  @override
  void dispose() {
    nombrePersonaController.dispose();
    telefonoController.dispose();
    contactoController.dispose();
    telefonoEmergenciaController.dispose();
    privadaController.dispose();
    casaController.dispose();
    codigoPostalController.dispose();
    agresorController.dispose();
    antecedentesController.dispose();
    super.dispose();
  }

  // SELECCIONAR FOTO DE LA PERSONA

  Future<void> seleccionarFotoPersona() async {
    try {
      final XFile? imagen = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (imagen == null) return;

      final bytes = await imagen.readAsBytes();

      if (!mounted) return;

      setState(() {
        fotoPersonaPath = imagen.path;
        fotoPersonaBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo seleccionar la fotografía.'),
        ),
      );
    }
  }

  // SELECCIONAR FOTO DEL AGRESOR

  Future<void> seleccionarFotoAgresor() async {
    try {
      final XFile? imagen = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (imagen == null) return;

      final bytes = await imagen.readAsBytes();

      if (!mounted) return;

      setState(() {
        fotoAgresorPath = imagen.path;
        fotoAgresorBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo seleccionar la fotografía.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Configuración inicial',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: navy,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            child: Text(
              ['Cuenta', 'Dirección', 'Agresor'][selectedSection],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: selectedSection,
              children: [
                _buildCuenta(),
                _buildDireccion(),
                _buildAgresor(),
              ],
            ),
          ),
          _buildNavigation(),
        ],
      ),
    );
  }

  // CUENTA

  Widget _buildCuenta() {
    return _section(
      'Datos de cuenta',
      [
        _label('Nombre de la persona *'),
        _field(
          nombrePersonaController,
          'Ingresa tu nombre completo',
        ),

        // FOTO DE PERFIL
        _label('Fotografía de perfil (opcional)'),

        InkWell(
          onTap: seleccionarFotoPersona,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            height: 155,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6F8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE1E5E9),
              ),
            ),
            child: fotoPersonaBytes == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 38,
                        color: Color(0xFF526477),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Toca para seleccionar tu fotografía',
                        style: TextStyle(
                          color: Color(0xFF526477),
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      fotoPersonaBytes!,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: seleccionarFotoPersona,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                fotoPersonaBytes == null
                    ? 'Seleccionar fotografía'
                    : 'Cambiar fotografía',
              ),
            ),
            if (fotoPersonaBytes != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    fotoPersonaBytes = null;
                    fotoPersonaPath = '';
                  });
                },
                child: const Text(
                  'Quitar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),

        _label('Teléfono *'),
        _field(
          telefonoController,
          'Ingresa tu número telefónico',
          soloNumeros: true,
          maxLength: 10,
        ),

        Row(
          children: [
            Expanded(
              child: _label(
                'Contacto de emergencia (opcional)',
              ),
            ),
            IconButton(
              tooltip: '¿Para qué sirve?',
              onPressed: _mostrarAyudaContacto,
              icon: const Icon(
                Icons.help_outline,
                color: Color(0xFF526477),
              ),
            ),
          ],
        ),

        _field(
          contactoController,
          'Nombre del contacto',
        ),

        _label('Teléfono de emergencia'),
        _field(
          telefonoEmergenciaController,
          'Teléfono del contacto',
          soloNumeros: true,
          maxLength: 10,
        ),
      ],
    );
  }

  void _mostrarAyudaContacto() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Contacto de emergencia'),
          content: const Text(
            'Esta persona podrá ser contactada si necesitas ayuda '
            'durante una situación de emergencia. Procura registrar '
            'a alguien de confianza que pueda responder rápidamente.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  // DIRECCIÓN

  Widget _buildDireccion() {
    return _section(
      'Datos del domicilio',
      [
        _label('Privada *'),
        _field(
          privadaController,
          'Nombre de la privada',
        ),

        _label('Número de casa *'),
        _field(
          casaController,
          'Ej. 12 o 12-A',
          permitirLetrasYNumeros: true,
        ),

        _label('Código postal *'),
        _field(
          codigoPostalController,
          'Código postal',
          soloNumeros: true,
          maxLength: 5,
        ),
      ],
    );
  }

  // AGRESOR

  Widget _buildAgresor() {
    return _section(
      'Datos del agresor',
      [
        _label('Nombre completo *'),
        _field(
          agresorController,
          'Nombre y apellidos',
        ),

        _label('Fotografía (opcional)'),

        InkWell(
          onTap: seleccionarFotoAgresor,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            width: double.infinity,
            height: 155,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6F8),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: const Color(0xFFE1E5E9),
              ),
            ),
            child: fotoAgresorBytes == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 38,
                        color: Color(0xFF526477),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Toca para seleccionar una fotografía',
                        style: TextStyle(
                          color: Color(0xFF526477),
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.memory(
                      fotoAgresorBytes!,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: seleccionarFotoAgresor,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                fotoAgresorBytes == null
                    ? 'Seleccionar fotografía'
                    : 'Cambiar fotografía',
              ),
            ),
            if (fotoAgresorBytes != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    fotoAgresorBytes = null;
                    fotoAgresorPath = '';
                  });
                },
                child: const Text(
                  'Quitar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),

        _label('Relación con la persona *'),

        DropdownButtonFormField<String>(
          initialValue: relacionSeleccionada,
          isExpanded: true,
          decoration: _decoration(
            'Selecciona una relación',
          ),
          items: relaciones.map((relacion) {
            return DropdownMenuItem<String>(
              value: relacion,
              child: Text(relacion),
            );
          }).toList(),
          onChanged: (valor) {
            setState(() {
              relacionSeleccionada = valor;
            });
          },
        ),

        _label('Antecedentes de agresiones (opcional)'),

        TextField(
          controller: antecedentesController,
          maxLines: 4,
          decoration: _decoration(
            'Describe agresiones previas, si las ha habido...',
          ),
        ),
      ],
    );
  }

  // COMPONENTES

  Widget _section(String title, List<Widget> children) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 22),
          ...children,
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 17,
        bottom: 8,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: navy,
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    bool soloNumeros = false,
    bool permitirLetrasYNumeros = false,
    int? maxLength,
  }) {
    final List<TextInputFormatter> formatters = [];

    if (soloNumeros) {
      formatters.add(
        FilteringTextInputFormatter.digitsOnly,
      );
    } else if (permitirLetrasYNumeros) {
      formatters.add(
        FilteringTextInputFormatter.allow(
          RegExp(r'[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ-]'),
        ),
      );
    }

    if (maxLength != null) {
      formatters.add(
        LengthLimitingTextInputFormatter(maxLength),
      );
    }

    return TextFormField(
      controller: controller,
      keyboardType: soloNumeros
          ? TextInputType.number
          : TextInputType.text,
      inputFormatters: formatters,
      maxLength: maxLength,
      decoration: _decoration(hint),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF5F6F8),
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide.none,
      ),
    );
  }

  // NAVEGACIÓN

  Widget _buildNavigation() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (selectedSection > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: isSaving
                      ? null
                      : () {
                          setState(() {
                            selectedSection--;
                          });
                        },
                  child: const Text('Anterior'),
                ),
              ),
            if (selectedSection > 0)
              const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                ),
                onPressed: isSaving ? null : _continue,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        selectedSection == 2
                            ? 'Guardar y continuar'
                            : 'Siguiente',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // VALIDACIÓN Y GUARDADO

  Future<void> _continue() async {
    String? error;

    if (selectedSection == 0) {
      final nombre = nombrePersonaController.text.trim();
      final telefono = telefonoController.text.trim();
      final contacto = contactoController.text.trim();
      final telefonoEmergencia =
          telefonoEmergenciaController.text.trim();

      if (nombre.isEmpty) {
        error = 'Ingresa el nombre completo de la persona.';
      } else if (telefono.length != 10) {
        error = 'El teléfono debe tener exactamente 10 dígitos.';
      } else if (contacto.isNotEmpty &&
          telefonoEmergencia.isEmpty) {
        error = 'Ingresa el teléfono del contacto de emergencia.';
      } else if (contacto.isEmpty &&
          telefonoEmergencia.isNotEmpty) {
        error = 'Ingresa el nombre del contacto de emergencia.';
      } else if (telefonoEmergencia.isNotEmpty &&
          telefonoEmergencia.length != 10) {
        error = 'El teléfono de emergencia debe tener 10 dígitos.';
      }
    }

    if (selectedSection == 1) {
      if (privadaController.text.trim().isEmpty) {
        error = 'Ingresa el nombre de la privada.';
      } else if (casaController.text.trim().isEmpty) {
        error = 'Ingresa el número de casa.';
      } else if (!RegExp(r'^\d{5}$').hasMatch(
        codigoPostalController.text.trim(),
      )) {
        error = 'El código postal debe tener exactamente 5 dígitos.';
      }
    }

    if (selectedSection == 2) {
      if (agresorController.text.trim().isEmpty) {
        error = 'Ingresa el nombre completo del agresor.';
      } else if (relacionSeleccionada == null) {
        error = 'Selecciona la relación con la persona.';
      }
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    if (selectedSection < 2) {
      setState(() {
        selectedSection++;
      });
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await ConfiguracionService.guardarConfiguracion(
        nombrePersona: nombrePersonaController.text.trim(),
        fotoPersonaPath: fotoPersonaPath,
        telefono: telefonoController.text.trim(),
        contactoEmergencia: contactoController.text.trim(),
        telefonoEmergencia:
            telefonoEmergenciaController.text.trim(),
        privada: privadaController.text.trim(),
        numeroCasa: casaController.text.trim(),
        codigoPostal: codigoPostalController.text.trim(),
        nombreAgresor: agresorController.text.trim(),
        relacionAgresor: relacionSeleccionada!,
        antecedentesAgresor:
            antecedentesController.text.trim(),
        fotoAgresorPath: fotoAgresorPath,
      );

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ClientesScreen(
            nombrePrivada: privadaController.text.trim(),
            nombrePersona: nombrePersonaController.text.trim(),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar la configuración. Intenta nuevamente.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }
}

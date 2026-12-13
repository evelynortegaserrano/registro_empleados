import 'package:flutter/material.dart';

// Datos de un empleado registrado.
class Empleado {
  final String nombre;
  final String identidad;
  final String correo;
  final String telefono;
  final String departamento;
  final String cargo;
  final DateTime fechaIngreso;
  final double salario;

  const Empleado({
    required this.nombre,
    required this.identidad,
    required this.correo,
    required this.telefono,
    required this.departamento,
    required this.cargo,
    required this.fechaIngreso,
    required this.salario,
  });
}

// Formato de fecha dd/mm/aaaa.
String formatoFecha(DateTime f) =>
    '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year}';

// Formato de salario en lempiras.
String formatoSalario(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');
  final entero = partes[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return 'L $entero.${partes[1]}';
}

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _identidadCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _cargoCtrl = TextEditingController();
  final _fechaCtrl = TextEditingController();
  final _salarioCtrl = TextEditingController();

  static const List<String> _departamentos = [
    'Administración',
    'Recursos Humanos',
    'Finanzas y Contabilidad',
    'Tecnología de la Información',
    'Mercadeo y Ventas',
    'Atención al Cliente',
    'Operaciones',
  ];

  String? _departamento;
  // Al cambiar este número se reconstruye la lista desplegable vacía.
  int _version = 0;
  DateTime? _fechaIngreso;
  final List<Empleado> _empleados = [];

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _identidadCtrl.dispose();
    _correoCtrl.dispose();
    _telefonoCtrl.dispose();
    _cargoCtrl.dispose();
    _fechaCtrl.dispose();
    _salarioCtrl.dispose();
    super.dispose();
  }

  // Validaciones
  String? _validarNombre(String? v) {
    final texto = v?.trim() ?? '';
    if (texto.isEmpty) return 'El nombre completo es obligatorio';
    if (texto.length < 3) return 'El nombre debe tener al menos 3 caracteres';
    return null;
  }

  String? _validarIdentidad(String? v) {
    final texto = v?.trim() ?? '';
    if (texto.isEmpty) return 'El número de identidad es obligatorio';
    if (!RegExp(r'^\d+$').hasMatch(texto)) return 'Solo se permiten números, sin espacios ni guiones';
    if (texto.length != 13) return 'La identidad debe tener exactamente 13 dígitos';
    return null;
  }

  String? _validarCorreo(String? v) {
    final texto = v?.trim() ?? '';
    if (texto.isEmpty) return 'El correo electrónico es obligatorio';
    final formato = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)*\.[a-zA-Z]{2,}$');
    if (!formato.hasMatch(texto)) return 'Ingrese un correo válido (ej.: nombre@dominio.com)';
    return null;
  }

  String? _validarTelefono(String? v) {
    final texto = v?.trim() ?? '';
    if (texto.isEmpty) return 'El teléfono es obligatorio';
    if (!RegExp(r'^\d+$').hasMatch(texto)) return 'Solo se permiten números, sin espacios ni guiones';
    if (texto.length != 8) return 'El teléfono debe tener exactamente 8 dígitos';
    return null;
  }

  String? _validarCargo(String? v) {
    if ((v?.trim() ?? '').isEmpty) return 'El cargo es obligatorio';
    return null;
  }

  String? _validarSalario(String? v) {
    final texto = (v ?? '').trim().replaceAll(',', '');
    if (texto.isEmpty) return 'El salario es obligatorio';
    final valor = double.tryParse(texto);
    if (valor == null) return 'Ingrese un número válido (ej.: 15000 o 15000.50)';
    if (valor <= 0) return 'El salario debe ser mayor que 0';
    return null;
  }

  // Acciones
  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaIngreso ?? hoy,
      firstDate: DateTime(hoy.year - 30),
      lastDate: DateTime(hoy.year + 1, 12, 31),
      helpText: 'Fecha de ingreso',
    );
    if (fecha == null) return;
    setState(() {
      _fechaIngreso = fecha;
      _fechaCtrl.text = formatoFecha(fecha);
    });
  }

  void _registrar() {
    // Valida todos los campos antes de registrar al empleado.
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revise los campos marcados en rojo')),
      );
      return;
    }

    final empleado = Empleado(
      nombre: _nombreCtrl.text.trim(),
      identidad: _identidadCtrl.text.trim(),
      correo: _correoCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim(),
      departamento: _departamento!,
      cargo: _cargoCtrl.text.trim(),
      fechaIngreso: _fechaIngreso!,
      salario: double.parse(_salarioCtrl.text.trim().replaceAll(',', '')),
    );

    setState(() => _empleados.insert(0, empleado));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green.shade700,
        content: Text('Empleado ${empleado.nombre} registrado correctamente'),
      ),
    );

    _limpiar();
  }

  void _limpiar() {
    _nombreCtrl.clear();
    _identidadCtrl.clear();
    _correoCtrl.clear();
    _telefonoCtrl.clear();
    _cargoCtrl.clear();
    _fechaCtrl.clear();
    _salarioCtrl.clear();
    setState(() {
      _departamento = null;
      _version++;
      _fechaIngreso = null;
    });
    FocusScope.of(context).unfocus();
  }

  // Interfaz
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de empleados'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      // SingleChildScrollView evita que el teclado cubra los campos.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Datos del empleado', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nombreCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarNombre,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _identidadCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Número de identidad',
                      hintText: '13 dígitos, sin guiones',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarIdentidad,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _correoCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      hintText: 'nombre@dominio.com',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarCorreo,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _telefonoCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono',
                      hintText: '8 dígitos',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarTelefono,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: ValueKey('departamento$_version'),
                    initialValue: _departamento,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Departamento',
                      prefixIcon: Icon(Icons.apartment_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: _departamentos
                        .map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) => setState(() => _departamento = v),
                    validator: (v) => v == null ? 'Seleccione un departamento' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cargoCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Cargo',
                      hintText: 'Ej.: Analista de sistemas',
                      prefixIcon: Icon(Icons.work_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarCargo,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _fechaCtrl,
                    readOnly: true,
                    onTap: _elegirFecha,
                    decoration: const InputDecoration(
                      labelText: 'Fecha de ingreso',
                      hintText: 'Toque para elegir la fecha',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (_) => _fechaIngreso == null ? 'Seleccione la fecha de ingreso' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _salarioCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Salario',
                      hintText: 'Ej.: 15000',
                      prefixIcon: Icon(Icons.payments_outlined),
                      prefixText: 'L ',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarSalario,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _registrar,
                    icon: const Icon(Icons.how_to_reg),
                    label: const Text('Registrar empleado'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text('Empleados registrados (${_empleados.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_empleados.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Aún no hay empleados registrados.'),
              )
            else
              ..._empleados.map((e) => _TarjetaEmpleado(empleado: e)),
          ],
        ),
      ),
    );
  }
}

// Resumen de un empleado registrado.
class _TarjetaEmpleado extends StatelessWidget {
  final Empleado empleado;

  const _TarjetaEmpleado({required this.empleado});

  @override
  Widget build(BuildContext context) {
    final e = empleado;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(e.nombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('${e.cargo} · ${e.departamento}'),
            const SizedBox(height: 4),
            Text('Identidad: ${e.identidad}'),
            Text('Correo: ${e.correo}'),
            Text('Teléfono: ${e.telefono}'),
            Text('Ingreso: ${formatoFecha(e.fechaIngreso)} · Salario: ${formatoSalario(e.salario)}'),
          ],
        ),
      ),
    );
  }
}
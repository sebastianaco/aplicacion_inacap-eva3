import 'package:flutter/material.dart';
import '../models/evaluacion.dart';
import '../services/evaluaciones_service.dart';

class NuevaEvaluacionScreen extends StatefulWidget {
  final VoidCallback onCreado;

  const NuevaEvaluacionScreen({super.key, required this.onCreado});

  @override
  State<NuevaEvaluacionScreen> createState() => _NuevaEvaluacionScreenState();
}

class _NuevaEvaluacionScreenState extends State<NuevaEvaluacionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _notaController = TextEditingController();
  final _servicio = EvaluacionesService();
  DateTime? fecha;
  bool _isDone = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _notaController.dispose();
    super.dispose();
  }

  Future<void> _crearEvaluacion() async {
    if (_formKey.currentState!.validate()) {
      final notaValue = _notaController.text;
      final nuevaEv = Evaluacion(
        id: '', // El ID se genera en Firestore, así que lo dejamos vacío
        title: _tituloController.text,
        nota: (notaValue.isNotEmpty) ? double.tryParse(notaValue) : null,
        dueDate: fecha,
        isDone: _isDone,
      );
      await _servicio.crearEvaluacion(nuevaEv);
      widget.onCreado(); // Recarga lista o navega
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nueva Evaluación'),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: InputDecoration(labelText: 'Título'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'El título es obligatorio'
                    : null,
              ),
              TextFormField(
                controller: _notaController,
                decoration: InputDecoration(labelText: 'Nota (opcional)'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return null;
                  if (double.tryParse(v) != null)
                    return null; // Si es un número válido, la validación pasa.

                  return 'Ingresa un número válido'; // Si no, muestra el error.
                },
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      fecha == null
                          ? 'Sin fecha de entrega'
                          : 'Entrega: ${fecha!.day}/${fecha!.month}/${fecha!.year}',
                    ),
                  ),
                  OutlinedButton(
                    child: Text('Seleccionar Fecha'),
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: fecha ?? DateTime.now(),
                        firstDate:
                            DateTime.now(), // RF11: No se puede elegir fecha anterior a hoy
                        lastDate: DateTime(2100),
                      );
                      if (pickedDate != null) {
                        setState(() => fecha = pickedDate);
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
              SwitchListTile(
                title: Text('Marcar como completada'),
                value: _isDone,
                onChanged: (bool value) {
                  setState(() {
                    _isDone = value;
                  });
                },
              ),
              ElevatedButton(
                onPressed: _crearEvaluacion,
                child: Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

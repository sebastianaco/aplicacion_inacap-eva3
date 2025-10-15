// lib/pantallas/evaluaciones.dart

import 'package:aplicacion_inacap/pantallas/nueva_evaluacion.dart';
import 'package:flutter/material.dart';
import '../models/evaluacion.dart';
import '../services/evaluaciones_service.dart';

class EvaluacionesScreen extends StatefulWidget {
  const EvaluacionesScreen({super.key});

  @override
  State<EvaluacionesScreen> createState() => _EvaluacionesScreenState();
}

class _EvaluacionesScreenState extends State<EvaluacionesScreen> {
  final _servicio = EvaluacionesService();
  List<Evaluacion> _evaluaciones = [];
  List<Evaluacion> _evaluacionesFiltradas = [];

  final _searchController = TextEditingController();
  int _filtroSeleccionado = 0; // 0: Todas, 1: Pendientes, 2: Completas

  @override
  void initState() {
    super.initState();
    _cargarEvaluaciones();
    _searchController.addListener(_filtrarEvaluaciones);
  }

  Future<void> _cargarEvaluaciones() async {
    var lista = await _servicio.obtenerEvaluaciones(); // RF13: Orden por fecha

    lista.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    setState(() {
      _evaluaciones = lista;
      _filtrarEvaluaciones();
    });
  }

  Widget _buildItem(Evaluacion ev) {
    bool vencida =
        (ev.dueDate != null &&
        ev.dueDate!.isBefore(DateTime.now()) &&
        !ev.isDone);
    Color itemColor = Colors.white;
    if (ev.isDone) {
      itemColor = Colors.green.shade100;
    } else if (vencida) {
      itemColor = Colors.red.shade100;
    } else {
      itemColor = Colors.yellow.shade100;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      elevation: 2.0,
      child: Dismissible(
        key: Key(ev.id),
        direction: DismissDirection.endToStart,
        background: Container(
          color: Colors.redAccent,
          child: Icon(Icons.delete),
        ),
        onDismissed: (_) {
          // Guarda el item y su posición antes de eliminarlo visualmente
          final itemEliminado = ev;
          final index = _evaluacionesFiltradas.indexOf(itemEliminado);
          setState(() {
            _evaluacionesFiltradas.removeAt(index);
            _evaluaciones.removeWhere((e) => e.id == itemEliminado.id);
          });

          ScaffoldMessenger.of(context)
              .showSnackBar(
                SnackBar(
                  content: Text('${itemEliminado.title} eliminada'),
                  action: SnackBarAction(
                    label: 'Deshacer',
                    onPressed: () {
                      // Si se presiona deshacer, reinserta el item en la lista
                      setState(() {
                        _evaluaciones.add(itemEliminado);
                        _cargarEvaluaciones(); // Recarga y reordena para mantener consistencia
                      });
                    },
                  ),
                ),
              )
              .closed
              .then((reason) {
                // Si el SnackBar se cierra sin presionar "Deshacer", elimina de Firestore
                if (reason != SnackBarClosedReason.action) {
                  _servicio.eliminarEvaluacion(itemEliminado.id);
                }
              });
        },
        child: ListTile(
          tileColor: itemColor,
          onTap: () {
            // Aquí se podría implementar la edición en el futuro (RF14)
          },
          title: Text(
            ev.title,
            style: TextStyle(
              decoration: ev.isDone ? TextDecoration.lineThrough : null,
              color: vencida ? Colors.red.shade800 : null,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            '${ev.nota != null ? 'Nota: ${ev.nota}' : ''}'
            '${ev.dueDate != null ? ' - Entrega: ${ev.dueDate!.day}/${ev.dueDate!.month}/${ev.dueDate!.year}' : ''}',
          ),
          trailing: Checkbox(
            value: ev.isDone,
            onChanged: (v) async {
              final nuevoEstado = v ?? false;
              await _servicio.actualizarEstado(ev.id, nuevoEstado);
              // Actualiza el estado localmente sin recargar toda la lista
              setState(() {
                final index = _evaluaciones.indexWhere((e) => e.id == ev.id);
                if (index != -1) _evaluaciones[index].isDone = nuevoEstado;
                _filtrarEvaluaciones();
              });
            },
          ),
        ),
      ),
    );
  }

  void _filtrarEvaluaciones() {
    List<Evaluacion> temp = _evaluaciones;
    String query = _searchController.text.toLowerCase();

    // RF8: Búsqueda por texto
    if (query.isNotEmpty) {
      temp = temp.where((ev) {
        final titleMatch = ev.title.toLowerCase().contains(query);
        final notaMatch =
            ev.nota?.toString().toLowerCase().contains(query) ?? false;
        return titleMatch || notaMatch;
      }).toList();
    }

    // RF9: Filtros rápidos
    if (_filtroSeleccionado == 1) {
      // Pendientes
      temp = temp.where((ev) => !ev.isDone).toList();
    } else if (_filtroSeleccionado == 2) {
      // Completas
      temp = temp.where((ev) => ev.isDone).toList();
    }

    setState(() {
      _evaluacionesFiltradas = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Evaluaciones INACAP')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar por título o nota',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Wrap(
            spacing: 8.0,
            children: [
              ChoiceChip(
                selectedColor: Colors.red.shade200,
                label: Text('Todas'),
                selected: _filtroSeleccionado == 0,
                onSelected: (s) => setState(() {
                  _filtroSeleccionado = 0;
                  _filtrarEvaluaciones();
                }),
              ),
              ChoiceChip(
                selectedColor: Colors.red.shade200,
                label: Text('Pendientes'),
                selected: _filtroSeleccionado == 1,
                onSelected: (s) => setState(() {
                  _filtroSeleccionado = 1;
                  _filtrarEvaluaciones();
                }),
              ),
              ChoiceChip(
                selectedColor: Colors.red.shade200,
                label: Text('Completas'),
                selected: _filtroSeleccionado == 2,
                onSelected: (s) => setState(() {
                  _filtroSeleccionado = 2;
                  _filtrarEvaluaciones();
                }),
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _cargarEvaluaciones,
              child: ListView(
                children: _evaluacionesFiltradas.map(_buildItem).toList(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // RF11: Navega a pantalla de nueva evaluación
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  NuevaEvaluacionScreen(onCreado: _cargarEvaluaciones),
            ),
          );
        },
        backgroundColor: Colors.red,
        child: Icon(Icons.add),
      ),
    );
  }
}

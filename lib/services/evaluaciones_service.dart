import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/evaluacion.dart';

class EvaluacionesService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _collection = 'evaluaciones';

  Future<List<Evaluacion>> obtenerEvaluaciones() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    final snapshot = await _db
        .collection(_collection)
        .where('userId', isEqualTo: user.uid)
        .get();
    return snapshot.docs
        .map((doc) => Evaluacion.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> crearEvaluacion(Evaluacion evaluacion) async {
    final user = _auth.currentUser;
    if (user == null) return;

    var data = evaluacion.toMap();
    data['userId'] = user.uid; // Agrega el ID del usuario
    await _db.collection(_collection).add(data);
  }

  Future<void> actualizarEstado(String id, bool isDone) async {
    await _db.collection(_collection).doc(id).update({'isDone': isDone});
  }

  Future<void> eliminarEvaluacion(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}

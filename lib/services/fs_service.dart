import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FsService {

  Stream<QuerySnapshot<Map<String, dynamic>>> eventosStream(bool filtrarPorUsuario) {
    final collection = FirebaseFirestore.instance.collection('eventos');
    if (filtrarPorUsuario) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      return collection.where('uid', isEqualTo: uid).snapshots();
    } else {
      return collection.snapshots();
    }
  }
  Future<void> addEvento(
    String titulo, 
    Timestamp fecha,
    String categoria,
    String lugar,
    String autor,
    String uid
    ) {
    return FirebaseFirestore.instance.collection('eventos').doc().set({
      'titulo': titulo,
      'fecha': fecha,
      'categoria': categoria,
      'lugar': lugar,
      'autor': autor,
      'uid': uid
    });
  }

  Future<void> deleteEvento(String id) {
    return FirebaseFirestore.instance.collection('eventos').doc(id).delete();
  }

  Future<QuerySnapshot> categorias(){
    return FirebaseFirestore.instance
        .collection('categorias')
        .orderBy('categoria')
        .get();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> evento(String eventoId) {
    return FirebaseFirestore.instance
        .collection('eventos')
        .doc(eventoId)
        .get();
  }
  Future<String?> categoria(String nombre) async {
    final query = await FirebaseFirestore.instance
        .collection('categorias')
        .where('categoria', isEqualTo: nombre)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.data()['foto'] as String?;
    } else {
      return null;
    }
  }
}
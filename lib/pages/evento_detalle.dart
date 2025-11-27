import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:proyecto/constant.dart';
import 'package:proyecto/services/fs_service.dart';
import 'package:proyecto/utils.dart';

class EventoDetalle extends StatefulWidget {
  final String eventoId;
  const EventoDetalle({super.key, required this.eventoId});

  @override
  State<EventoDetalle> createState() => _EventoDetalleState();
}

class _EventoDetalleState extends State<EventoDetalle> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.appbar,
        title: Row(
          children: const [
            Icon(Icons.event, size: 30,),
            SizedBox(width: 10),
            Text('Detalle del Evento', style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold, fontSize: 25),),
          ],
        ),
      ),
      body: Container(
        color: AppColors.fondo,
        padding: const EdgeInsets.all(10),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.fondo,
            borderRadius: BorderRadius.circular(8),
          ),
          child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: FsService().evento(widget.eventoId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Center(child: Text("Evento no encontrado"));
              }

              final data = snapshot.data!.data()!;
              return ListView(
                children: [
                  ListTile(
                    title: const Text('Título',style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold),),
                    subtitle: Text(data['titulo'],style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                  ),
                  ListTile(
                    title: const Text('Fecha',style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                    subtitle: Text(Utils.formatearFecha(data['fecha']),style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                  ),
                  FutureBuilder<String?>(
                    future: FsService().categoria(data['categoria']),
                    builder: (context, catSnapshot) {
                      if (catSnapshot.connectionState == ConnectionState.waiting) {
                        return const ListTile(
                          leading: CircularProgressIndicator(),
                          title: Text('Categoría',style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                          subtitle: Text('Cargando...',style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                        );
                      }
                      final imagen = catSnapshot.data ?? 'images/default.png';
                      return ListTile(
                        leading: Image.asset(
                          imagen,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                        title: const Text('Categoría',style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                        subtitle: Text(data['categoria'],style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                      );
                    },
                  ),
                  ListTile(
                    title: const Text('Lugar',style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                    subtitle: Text(data['lugar'],style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                  ),
                  ListTile(
                    title: const Text('Autor',style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                    subtitle: Text(data['autor'],style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold)),
                  ),
                  if (FirebaseAuth.instance.currentUser?.uid == data['uid'])
                      ElevatedButton.icon(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Confirmar borrado"),
                              content: const Text("¿Estás seguro de que quieres borrar este evento?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text("Cancelar"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text("Borrar"),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await FsService().deleteEvento(widget.eventoId);

                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Evento borrado exitosamente",style: TextStyle(color: Colors.black),),
                                  duration: Duration(seconds: 2),
                                  backgroundColor: AppColors.quinaryColor,
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.delete, color: AppColors.secondaryColor),
                        label: const Text(
                          'Borrar',
                          style: TextStyle(color: AppColors.secondaryColor, fontWeight: FontWeight.bold,
                                  fontSize: 20),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.boton,
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

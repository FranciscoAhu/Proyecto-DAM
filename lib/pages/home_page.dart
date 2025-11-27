// ignore_for_file: prefer_interpolation_to_compose_strings

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:proyecto/constant.dart';
import 'package:proyecto/pages/evento_add.dart';
import 'package:proyecto/pages/evento_detalle.dart';
import 'package:proyecto/services/auth_method.dart';
import 'package:proyecto/services/fs_service.dart';
import 'package:proyecto/utils.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool filtrarPorUsuario = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.appbar,
        title: Row(
          children: const [
            Icon(Icons.home, color: AppColors.texto,size: 30,),
            SizedBox(width: 20),
            Text('Eventos', style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold, fontSize: 25),),
          ],
        ),
        actions: [
          IconButton(
            iconSize: 35,
            icon: const Icon(Icons.add, color: AppColors.texto,),
            onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EventoAddPage()),
                );
              },
          ),
          IconButton(
            iconSize: 35,
            icon: Icon(
              filtrarPorUsuario
                  ? Icons.filter_list_off_outlined
                  : Icons.filter_list,
              color: AppColors.texto,
            ),
            onPressed: () {
              setState(() {
                filtrarPorUsuario = !filtrarPorUsuario;
              });
            },
          ),
          IconButton(
            iconSize: 35,
            icon: const Icon(Icons.logout, color: AppColors.texto,),
            onPressed: () async {
              await GoogleSignInService.signOut();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 750,
            child: Container(
              color: AppColors.fondo,
              padding: const EdgeInsets.only(top: 5, left: 5, right: 5),
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FsService().eventosStream(filtrarPorUsuario),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No hay eventos"));
                  }
                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var evento = snapshot.data!.docs[index];
                      final colores = [
                        AppColors.primaryColor,
                        AppColors.secondaryColor,
                        AppColors.tertiaryColor,
                        AppColors.quaternaryColor,
                        AppColors.quinaryColor,
                      ];
                      final backgroundColor =
                          colores[index % colores.length];
                      return Card(
                        color: backgroundColor,
                        margin: const EdgeInsets.all(5),
                        child: SizedBox(
                          height: 150 ,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(10),
                            title: Text(evento['titulo'],
                              style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold,color: AppColors.texto),),
                            
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 40),
                              child: Text(
                                Utils.formatearFecha(evento['fecha']) +
                                    ' - ' + evento['categoria'],
                                    style: TextStyle(fontSize: 18, color: AppColors.texto),),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.texto,),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EventoDetalle(eventoId: evento.id),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          Expanded(child: SizedBox(
            child: Container(
              color: AppColors.appbar,
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 8),
            ),
          )
        )
        ],
      ),
    );
  }
}

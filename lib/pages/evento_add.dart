import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:proyecto/constant.dart';
import 'package:proyecto/services/fs_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:proyecto/utils.dart';

class EventoAddPage extends StatefulWidget {
  @override
  _EventoAddPageState createState() => _EventoAddPageState();
}

class _EventoAddPageState extends State<EventoAddPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _fechaController = TextEditingController();
  final TextEditingController _lugarController = TextEditingController();

  String? fechaFinal;
  String? categoriaSeleccionada;

  Future<void> _seleccionarFechaHora() async {
    DateTime? fecha = await showDatePicker(
      context: context,
      initialDate: TimeUtils.chileToday(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (fecha != null) {
      TimeOfDay? hora = await showTimePicker(
        context: context,
        initialTime: TimeUtils.chileNowTimeOfDay(), 
      );

      if (hora != null) {
        final fechaHora = DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
          hora.hour,
          hora.minute,
        );
        final chileLocal = Utils.guardarFecha(fechaHora);

        final fechaUtc = TimeUtils.toUtcFromChile(chileLocal);
        final formato = DateFormat("dd/MM/yyyy HH:mm");
        _fechaController.text = formato.format(chileLocal);
        fechaFinal = formato.format(fechaUtc);
        
      }
    }
  }


  void _guardarEvento() async {
    if (_formKey.currentState!.validate()) {
      User? usuario = FirebaseAuth.instance.currentUser;
      String? autor = usuario?.displayName ?? "Anónimo";
      String uid = usuario?.uid ?? "";
      await FsService().addEvento(
        _tituloController.text.trim(),
        Timestamp.fromDate(DateFormat("dd/MM/yyyy HH:mm").parse(fechaFinal!.trim())
        ),
        categoriaSeleccionada!,
        _lugarController.text.trim(),
        autor,
        uid,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Agregar Evento", style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.bold, fontSize: 25),), backgroundColor: AppColors.appbar,),
      body: Container(
        color: AppColors.fondo,
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: InputDecoration(labelText: "Título"),
                validator: (value) =>
                    value == null || value.isEmpty ? "Ingrese título" : null,
              ),
              TextFormField(
                controller: _fechaController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Fecha y Hora (DD/MM/YYYY HH:mm)",
                  suffixIcon: IconButton(
                    icon: Icon(Icons.calendar_today),
                    onPressed: _seleccionarFechaHora,
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty
                        ? "Seleccione fecha y hora"
                        : (() {
                            try {
                              final formato = DateFormat("dd/MM/yyyy HH:mm");
                              final fechaIngresada = formato.parseStrict(value);
                              final ahoraChile = TimeUtils.chileNowDateTime();

                              if (fechaIngresada.isBefore(ahoraChile)) {
                                return "La fecha no puede ser anterior a la actual";
                              }
                            } catch (e) {
                              return "Formato de fecha inválido";
                            }
                            return null;
                          })(),
              ),
              TextFormField(
                controller: _lugarController,
                decoration: InputDecoration(labelText: "Lugar"),
                validator: (value) =>
                    value == null || value.isEmpty ? "Ingrese lugar" : null,
              ),

              Container(
                margin: const EdgeInsets.only(top: 16.0),
                child: FutureBuilder<QuerySnapshot>(
                  future: FsService().categorias(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData ||
                        snapshot.connectionState == ConnectionState.waiting) {
                      return Text('Cargando categorías...');
                    }

                    var categorias = snapshot.data!.docs;
                    return DropdownButtonFormField<String>(
                      validator: (categoria) {
                        if (categoria == null) {
                          return 'Indique la categoría';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: 'Categoría',
                      ),
                      items: categorias.map((categoria) {
                        return DropdownMenuItem<String>(
                          value: categoria['categoria'].toString(),
                          child: Text(categoria['categoria']),
                        );
                      }).toList(),
                      onChanged: (valor) {
                        categoriaSeleccionada = valor;
                      },
                    );
                  },
                ),
              ),

              SizedBox(height: 40),
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.boton,
                    padding: EdgeInsets.symmetric(vertical: 15),
                  ),
                onPressed: _guardarEvento,
                child: Text("Guardar Evento", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.secondaryColor),),
                
              ),
            ],
          ),
        ),
      ),
    );
  }
}

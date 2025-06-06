import 'package:flutter/material.dart';
import 'package:hospedaje_f1/src/layout/layout.dart';
import 'package:hospedaje_f1/core/colors.dart';
import 'package:hospedaje_f1/src/cleaning/services/cleaning_service.dart';
import 'package:hospedaje_f1/src/cleaning/models/cleaning.dart';
import 'package:hospedaje_f1/src/cleaning/services/room_service.dart';
import 'package:hospedaje_f1/src/cleaning/models/room.dart';
import 'package:intl/intl.dart';

class CleaningHistoryViewScreen extends StatefulWidget {
  const CleaningHistoryViewScreen({super.key});

  @override
  _CleaningHistoryViewScreenState createState() =>
      _CleaningHistoryViewScreenState();
}

class _CleaningHistoryViewScreenState extends State<CleaningHistoryViewScreen> {
  late Future<Cleaning?> _cleaning;
  late Future<Room?> _room;
  final DateFormat dateFormatter = DateFormat("yyyy-MM-dd HH:mm:ss");

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cleaningId = ModalRoute.of(context)!.settings.arguments as int;
    _cleaning = CleaningService.getCleaningById(cleaningId);
    _loadRoom(cleaningId);
  }

  Future<void> _loadRoom(int cleaningId) async {
    final cleaning = await CleaningService.getCleaningById(cleaningId);
    if (cleaning != null) {
      setState(() {
        _room = RoomService.getRoomById(cleaning.roomId);
      });
    }
  }

  Future<void> _refreshCleaning() async {
    final cleaningId = ModalRoute.of(context)!.settings.arguments as int;
    setState(() {
      _cleaning = CleaningService.getCleaningById(cleaningId);
      _loadRoom(cleaningId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Layout(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: FutureBuilder<Cleaning?>(
          future: _cleaning,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData) {
              return Center(child: Text('No se encontró la limpieza.'));
            } else {
              final cleaning = snapshot.data!;

              return RefreshIndicator(
                onRefresh: _refreshCleaning,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Cabecera de la pantalla
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        margin: EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: IconButton(
                                icon: Icon(Icons.arrow_back),
                                onPressed: () => Navigator.pop(context),
                                color: Colors.black,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                child: Text(
                                  'Detalles de Limpieza',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Sección de detalles de limpieza
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Container(
                          constraints: BoxConstraints(
                            minWidth: 300,
                            maxWidth: 600,
                          ),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FutureBuilder<Room?>(
                                future: _room,
                                builder: (context, roomSnapshot) {
                                  if (roomSnapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return Text('Habitación: Cargando...');
                                  } else if (roomSnapshot.hasError) {
                                    return Text(
                                        'Habitación: ${cleaning.roomId}');
                                  } else if (roomSnapshot.hasData &&
                                      roomSnapshot.data != null) {
                                    return Text(
                                        'Habitación: ${roomSnapshot.data!.roomNumber}');
                                  } else {
                                    return Text(
                                        'Habitación: ${cleaning.roomId}');
                                  }
                                },
                              ),
                              SizedBox(height: 8),
                              Text('Estado: ${cleaning.status}'),
                              SizedBox(height: 8),
                              Text('Fecha de inicio: ${dateFormatter.format(cleaning.startDate)}'),
                              SizedBox(height: 8),
                              if (cleaning.endDate != null)
                                Text('Fecha de finalización: ${dateFormatter.format(cleaning.endDate!)}'),
                              if (cleaning.cancellationDate != null) ...[
                                SizedBox(height: 8),
                                Text('Fecha de cancelación: ${dateFormatter.format(cleaning.cancellationDate!)}'),
                              ],
                            ],
                          ),
                        ),
                      ),

                      // Sección de incidencias
                      if (cleaning.incidents == null ||
                          cleaning.incidents!.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: Text(
                                'No hay incidencias registradas',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Incidencias:',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary500,
                                  ),
                                ),
                                SizedBox(height: 12),
                                ...cleaning.incidents!.map((incident) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Descripción: ${incident.description}',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                      SizedBox(height: 8),

                                      // Sección de fotos
                                      if (incident.incidentPhotos == null ||
                                          incident.incidentPhotos!.isEmpty)
                                        Center(
                                          child: Text(
                                            'No hay fotos de esta incidencia',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontStyle: FontStyle.italic,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        )
                                      else
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Fotos:',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Center(
                                              child: Wrap(
                                                alignment: WrapAlignment.center,
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: incident
                                                    .incidentPhotos!
                                                    .map((photo) {
                                                  return Container(
                                                    width: 120,
                                                    height: 120,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      border: Border.all(
                                                          color: Colors
                                                              .grey[300]!),
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      child: Image.network(
                                                        photo.imageUrl,
                                                        fit: BoxFit.cover,
                                                        loadingBuilder: (context,
                                                            child,
                                                            loadingProgress) {
                                                          if (loadingProgress ==
                                                              null) {
                                                            return child;
                                                          }
                                                          return Center(
                                                            child:
                                                                CircularProgressIndicator(
                                                              value: loadingProgress
                                                                          .expectedTotalBytes !=
                                                                      null
                                                                  ? loadingProgress
                                                                          .cumulativeBytesLoaded /
                                                                      loadingProgress
                                                                          .expectedTotalBytes!
                                                                  : null,
                                                            ),
                                                          );
                                                        },
                                                        errorBuilder: (context,
                                                            error, stackTrace) {
                                                          return Container(
                                                            color: Colors
                                                                .grey[200],
                                                            child: Center(
                                                              child: Icon(
                                                                  Icons
                                                                      .broken_image,
                                                                  color: Colors
                                                                          .grey[
                                                                      400]),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      SizedBox(height: 16),
                                      Divider(),
                                      SizedBox(height: 8),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

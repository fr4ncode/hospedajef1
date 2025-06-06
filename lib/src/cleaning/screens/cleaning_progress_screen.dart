import 'package:flutter/material.dart';
import 'package:hospedaje_f1/src/layout/layout.dart';
import 'package:hospedaje_f1/core/colors.dart';
import 'package:hospedaje_f1/src/navigation/routes.dart';
import 'package:hospedaje_f1/src/cleaning/services/cleaning_service.dart';
import 'package:hospedaje_f1/src/cleaning/services/room_service.dart';
import 'package:hospedaje_f1/src/cleaning/models/room.dart';
import 'package:hospedaje_f1/src/incidents/screens/incidence_form.dart';
import 'package:hospedaje_f1/src/cleaning/models/cleaning.dart';
import 'package:hospedaje_f1/src/incidents/screens/photo_incident_form.dart';

class CleaningProgressScreen extends StatefulWidget {
  final int cleaningId;
  final int roomId;

  const CleaningProgressScreen(
      {super.key, required this.cleaningId, required this.roomId});

  @override
  _CleaningProgressScreenState createState() => _CleaningProgressScreenState();
}

class _CleaningProgressScreenState extends State<CleaningProgressScreen> {
  bool _isLoading = false;
  String _roomStatus = 'Limpiando';
  Cleaning? _cleaning;
  late Future<Room?> _roomFuture;

  @override
  void initState() {
    super.initState();
    _roomFuture = RoomService.getRoomById(widget.roomId);
    _getCleaningDetails();
  }

  Future<void> _getCleaningDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      Cleaning? cleaning =
          await CleaningService.getCleaningById(widget.cleaningId);
      setState(() {
        _cleaning = cleaning;
      });
    } catch (e) {
      setState(() {
        _cleaning = null;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _finishCleaning() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await CleaningService.updateCleaningStatus(
          widget.cleaningId, 'TERMINADO');
      setState(() {
        _roomStatus = 'Limpieza terminada';
      });

      Navigator.pushReplacementNamed(context, AppRoutes.roomList);
    } catch (e) {
      setState(() {
        _roomStatus = 'Error al terminar la limpieza';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelCleaning() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await CleaningService.updateCleaningStatus(
          widget.cleaningId, 'CANCELADO');
      setState(() {
        _roomStatus = 'Limpieza cancelada';
      });

      Navigator.pushReplacementNamed(context, AppRoutes.roomList);
    } catch (e) {
      setState(() {
        _roomStatus = 'Error al cancelar la limpieza';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showIncidenceModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.secondary300,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.9,
              ),
              child: IncidenceForm(
                cleaningId: widget.cleaningId,
                onCancel: () => Navigator.of(context).pop(),
                onSaveComplete: (success) async {
                  if (success) {
                    Navigator.of(context).pop();
                    await _getCleaningDetails();
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Layout(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'Limpieza en Proceso',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
              FutureBuilder<Room?>(
                future: _roomFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Error al cargar la habitación.'),
                    );
                  }

                  final room = snapshot.data;

                  if (room == null) {
                    return const Center(
                      child: Text('Habitación no encontrada.'),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      children: [
                        // Contenedor detalles habitación (nombre, descripción, productos)
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Habitación ${room.roomNumber}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.normal,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                room.description,
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(height: 20),
                              if (room.productsAssignments.isNotEmpty) ...[
                                const Text(
                                  'Productos',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: room.productsAssignments.length,
                                  itemBuilder: (context, index) {
                                    final product = room.productsAssignments[index];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            product.productName,
                                            style: const TextStyle(fontSize: 16),
                                          ),
                                          Text(
                                            'x${product.quantity}',
                                            style: const TextStyle(fontSize: 16),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                        //boton de incidencia
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Incidencias',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _showIncidenceModal,
                                    icon: const Icon(Icons.add),
                                    color: AppColors.primary300,
                                    iconSize: 28,
                                    tooltip: 'Agregar Incidencia',
                                  ),
                                ],
                              ),
                               // Mostrar las incidencias si existen
                          if (_cleaning != null &&
                              _cleaning!.incidents != null &&
                              _cleaning!.incidents!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ..._cleaning!.incidents!.map((incident) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4.0),
                                          child: Text(
                                            'Descripción: ${incident.description}',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                        ),

                                        // Mostrar fotos de la incidencia
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 6.0),
                                          child: Text(
                                            'Fotos:',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),

                                        if (incident.incidentPhotos == null ||
                                            incident.incidentPhotos!.isEmpty)
                                          Center(
                                            child: GestureDetector(
                                              onTap: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => Dialog(
                                                    backgroundColor:
                                                        AppColors.secondary300,
                                                    insetPadding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 16,
                                                            vertical: 16),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              12.0),
                                                      child: PhotoIncidentForm(
                                                        incidentId: incident.id,
                                                        onCancel: () =>
                                                            Navigator.of(
                                                                    context)
                                                                .pop(),
                                                        onUploadComplete:
                                                            (success) {
                                                          Navigator.of(context)
                                                              .pop();
                                                          if (success) {
                                                            _getCleaningDetails();
                                                          }
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Container(
                                                width: 130,
                                                height: 130,
                                                margin: const EdgeInsets.only(
                                                    top: 6.0),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[200],
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                      color: Colors.grey[400]!,
                                                      width: 1),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.photo,
                                                      size: 40,
                                                      color: Colors.grey[600],
                                                    ),
                                                    SizedBox(height: 8),
                                                    Text(
                                                      'No hay fotos',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.grey[600],
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4),
                                                    Icon(
                                                      Icons.add_circle_outline,
                                                      size: 24,
                                                      color:
                                                          AppColors.primary500,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),

                                        if (incident.incidentPhotos != null &&
                                            incident.incidentPhotos!.isNotEmpty)
                                          Container(
                                            width: double.infinity,
                                            padding:
                                                const EdgeInsets.only(top: 6.0),
                                            child: Column(
                                              children: [
                                                LayoutBuilder(
                                                  builder:
                                                      (context, constraints) {
                                                    final availableWidth =
                                                        constraints.maxWidth;
                                                    final itemWidth =
                                                        130.0 + 6.0;
                                                    final itemsPerRow =
                                                        (availableWidth /
                                                                itemWidth)
                                                            .floor();
                                                    final rowWidth =
                                                        itemsPerRow *
                                                                itemWidth -
                                                            6.0;

                                                    return SingleChildScrollView(
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      child: SizedBox(
                                                        width: rowWidth,
                                                        child: Wrap(
                                                          alignment:
                                                              WrapAlignment
                                                                  .center,
                                                          spacing: 6.0,
                                                          runSpacing: 6.0,
                                                          children: [
                                                            // Botón para agregar foto
                                                            SizedBox(
                                                              width: 130,
                                                              height: 130,
                                                              child:
                                                                  GestureDetector(
                                                                onTap: () {
                                                                  showDialog(
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (context) =>
                                                                            Dialog(
                                                                      backgroundColor:
                                                                          AppColors
                                                                              .secondary300,
                                                                      insetPadding: EdgeInsets.symmetric(
                                                                          horizontal:
                                                                              16,
                                                                          vertical:
                                                                              16),
                                                                      shape:
                                                                          RoundedRectangleBorder(
                                                                        borderRadius:
                                                                            BorderRadius.circular(12),
                                                                      ),
                                                                      child:
                                                                          Padding(
                                                                        padding:
                                                                            const EdgeInsets.all(0.0),
                                                                        child:
                                                                            PhotoIncidentForm(
                                                                          incidentId:
                                                                              incident.id,
                                                                          onCancel: () =>
                                                                              Navigator.of(context).pop(),
                                                                          onUploadComplete:
                                                                              (success) {
                                                                            Navigator.of(context).pop();
                                                                            if (success) {
                                                                              _getCleaningDetails();
                                                                            }
                                                                          },
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  );
                                                                },
                                                                child:
                                                                    Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: Colors
                                                                            .grey[
                                                                        200],
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(8),
                                                                    border: Border.all(
                                                                        color: Colors.grey[
                                                                            400]!,
                                                                        width:
                                                                            1),
                                                                  ),
                                                                  child: Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Icon(
                                                                        Icons
                                                                            .add_a_photo,
                                                                        size:
                                                                            40,
                                                                        color: AppColors
                                                                            .primary500,
                                                                      ),
                                                                      SizedBox(
                                                                          height:
                                                                              8),
                                                                      Text(
                                                                        'Agregar foto',
                                                                        style:
                                                                            TextStyle(
                                                                          fontSize:
                                                                              14,
                                                                          color:
                                                                              AppColors.primary500,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ),

                                                            // Fotos existentes
                                                            ...incident
                                                                .incidentPhotos!
                                                                .map((photo) {
                                                              return SizedBox(
                                                                width: 130,
                                                                height: 130,
                                                                child:
                                                                    Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(8),
                                                                    border: Border.all(
                                                                        color: Colors
                                                                            .grey[300]!),
                                                                  ),
                                                                  child: Stack(
                                                                    children: [
                                                                      ClipRRect(
                                                                        borderRadius:
                                                                            BorderRadius.circular(8),
                                                                        child: Image
                                                                            .network(
                                                                          photo
                                                                              .imageUrl,
                                                                          width:
                                                                              double.infinity,
                                                                          height:
                                                                              double.infinity,
                                                                          fit: BoxFit
                                                                              .cover,
                                                                          loadingBuilder: (BuildContext context,
                                                                              Widget child,
                                                                              ImageChunkEvent? loadingProgress) {
                                                                            if (loadingProgress ==
                                                                                null) {
                                                                              return child;
                                                                            }
                                                                            return Center(
                                                                              child: CircularProgressIndicator(
                                                                                value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                                                              ),
                                                                            );
                                                                          },
                                                                          errorBuilder: (BuildContext context,
                                                                              Object error,
                                                                              StackTrace? stackTrace) {
                                                                            return Container(
                                                                              color: Colors.grey[200],
                                                                              child: Center(
                                                                                child: Icon(Icons.broken_image, color: Colors.grey[400]),
                                                                              ),
                                                                            );
                                                                          },
                                                                        ),
                                                                      ),
                                                                      Positioned(
                                                                        bottom:
                                                                            0,
                                                                        left: 0,
                                                                        right:
                                                                            0,
                                                                        child:
                                                                            Container(
                                                                          padding:
                                                                              EdgeInsets.all(4),
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            color:
                                                                                Colors.black.withOpacity(0.5),
                                                                            borderRadius:
                                                                                BorderRadius.only(
                                                                              bottomLeft: Radius.circular(8),
                                                                              bottomRight: Radius.circular(8),
                                                                            ),
                                                                          ),
                                                                          child:
                                                                              Text(
                                                                            'Foto ${incident.incidentPhotos!.indexOf(photo) + 1}',
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style:
                                                                                TextStyle(
                                                                              fontSize: 12,
                                                                              color: Colors.white,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              );
                                                            }),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        const SizedBox(height: 16),
                                      ],
                                    );
                                  }),
                                ],
                              ),
                            ),
                          //fin-mostrar-incidencias
                          //
                            
                            ],
                          ),
                        ),

                       


                        const SizedBox(height: 16),

                        // Contenedor botones Terminar y Cancelar limpieza
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                          child: Column(
                            children: [
                              ElevatedButton(
                                onPressed: _isLoading ? null : _finishCleaning,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary500,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  _isLoading ? 'Terminando...' : 'Terminar Limpieza',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondary100,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _isLoading ? null : _cancelCleaning,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  _isLoading ? 'Cancelando...' : 'Cancelar Limpieza',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

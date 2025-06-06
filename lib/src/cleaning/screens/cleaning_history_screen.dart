import 'package:flutter/material.dart';
import 'package:hospedaje_f1/src/layout/layout.dart';
import 'package:hospedaje_f1/src/navigation/routes.dart';
import 'package:hospedaje_f1/src/cleaning/services/cleaning_service.dart';
import 'package:hospedaje_f1/src/cleaning/models/cleaning.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hospedaje_f1/core/colors.dart';

class CleaningHistoryScreen extends StatefulWidget {
  const CleaningHistoryScreen({super.key});

  @override
  _CleaningHistoryScreenState createState() => _CleaningHistoryScreenState();
}

class _CleaningHistoryScreenState extends State<CleaningHistoryScreen> {
  int _currentPage = 0;
  int _itemsPerPage = 10;
  int _totalItems = 0;
  int _totalPages = 0;
  bool _isLoading = false;
  List<Cleaning> _cleanings = [];
  int? _employeeId;

  @override
  void initState() {
    super.initState();
    _loadEmployeeIdAndCleanings();
  }

  Future<void> _loadEmployeeIdAndCleanings() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('employeeId');
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Empleado no encontrado.')),
      );
      return;
    }
    setState(() => _employeeId = id);
    _loadCleanings();
  }

  Future<void> _loadCleanings() async {
    if (_employeeId == null) return;
    setState(() => _isLoading = true);
    try {
      final response = await CleaningService.getCleaningsByEmployeeId(
        _employeeId!,
        page: _currentPage,
        size: _itemsPerPage,
        sort: 'id,desc',
      );
      setState(() {
        _cleanings = (response['content'] as List)
            .map((e) => Cleaning.fromJson(e))
            .toList();
        _totalItems = response['totalElements'];
        _totalPages = response['totalPages'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al cargar limpiezas: $e')));
    }
  }

  List<int> _getPaginationOptions() {
    if (_totalItems <= 25) {
      return [];
    } else if (_totalItems <= 50) {
      return [10, 25];
    } else if (_totalItems <= 100) {
      return [10, 25, 50];
    } else {
      return [10, 25, 50, 100];
    }
  }

  void _changeItemsPerPage(int? newSize) {
    if (newSize != null && newSize != _itemsPerPage) {
      setState(() {
        _itemsPerPage = newSize;
        _currentPage = 0;
      });
      _loadCleanings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Layout(
      child: Scaffold(
        backgroundColor: AppColors.secondary300,
        body: SingleChildScrollView(
          child: Column(
            children: [
              _header(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    if (_getPaginationOptions().isNotEmpty)
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: 16),
                        padding: EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: Offset(0, 3))
                          ],
                        ),
                        child: _itemsPerPageSelector(),
                      ),
                    _isLoading
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : _cleanings.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text('No hay limpiezas disponibles.'),
                              )
                            : _cleaningsList(),
                    if (_totalItems > _itemsPerPage) _paginationControls(),
                  ],
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.home),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Historial de Limpiezas',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemsPerPageSelector() {
    final options = _getPaginationOptions();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Mostrar',
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
        SizedBox(width: 8),
        DropdownButton<int>(
          value: _itemsPerPage,
          underline: SizedBox(),
          icon: Icon(Icons.arrow_drop_down, color: Colors.black),
          style: TextStyle(fontSize: 18, color: Colors.black87),
          items: options
              .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
              .toList(),
          onChanged: _changeItemsPerPage,
        ),
        SizedBox(width: 8),
        Text(
          'limpiezas',
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ],
    );
  }

  Widget _cleaningsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 16),
      itemCount: _cleanings.length,
      itemBuilder: (context, index) {
        final cleaning = _cleanings[index];
        final isEven = index.isEven;
        return Card(
          margin: EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 1.5,
          color: isEven ? Colors.grey[200] : Colors.white,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.cleaningHistoryView,
              arguments: cleaning.id,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${cleaning.startDate.day}/${cleaning.startDate.month}/${cleaning.startDate.year.toString().substring(2)} - '
                          '${cleaning.startDate.hour}:${cleaning.startDate.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            Text('Estado: ',
                                style:
                                    TextStyle(fontSize: 18, color: Colors.grey[800])),
                                cleaning.status == 'En Proceso'
                                ? GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.cleaningProgress,
                                    arguments: {
                                      'cleaningId': cleaning.id,
                                      'roomId': cleaning.roomId,
                                    },
                                  ),
                                  child: Text(
                                    'En proceso',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.black,
                                    ),
                                  ),
                                )

                                : Text(cleaning.status,
                                    style: TextStyle(
                                        fontSize: 16, color: Colors.black87)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.visibility, color: Colors.grey[600], size: 26),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _paginationControls() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _paginationButton(
            icon: Icons.chevron_left,
            enabled: _currentPage > 0,
            onPressed: () {
              setState(() => _currentPage--);
              _loadCleanings();
            },
          ),
          SizedBox(width: 16),
          Text(
            'Página ${_currentPage + 1} de $_totalPages',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          SizedBox(width: 16),
          _paginationButton(
            icon: Icons.chevron_right,
            enabled: _currentPage < _totalPages - 1,
            onPressed: () {
              setState(() => _currentPage++);
              _loadCleanings();
            },
          ),
        ],
      ),
    );
  }

  Widget _paginationButton(
      {required IconData icon, required bool enabled, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: enabled ? Colors.grey[700] : Colors.grey[400],
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(icon: Icon(icon, color: Colors.white), onPressed: enabled ? onPressed : null),
    );
  }
}

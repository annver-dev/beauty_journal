import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/appointment_model.dart';
import 'package:focus/data/models/client_model.dart';
import 'package:focus/features/category/bloc/category_bloc.dart';
import 'package:focus/features/clients/bloc/clients_bloc.dart';
import 'package:focus/features/clients/bloc/clients_state.dart';
import 'package:focus/features/day/bloc/day_bloc.dart';
import 'package:focus/features/day/ui/widgets/photo_report_widget.dart';
import 'package:focus/uikit/common/pill_spinner_dropdown.dart';
import 'package:focus/uikit/common/time__picker.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:intl/intl.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';

class AppointmentDialog extends StatefulWidget {
  final DateTime selectedDate;
  final AppointmentModel? existingAppointment;

  const AppointmentDialog({
    super.key,
    required this.selectedDate,
    this.existingAppointment,
  });

  @override
  State<AppointmentDialog> createState() => _AppointmentDialogState();
}

class _AppointmentDialogState extends State<AppointmentDialog> {
  final _formKey = GlobalKey<FormState>();

  late TimeOfDay _time;
  final _clientNameController = TextEditingController();
  final _clientPhoneController = TextEditingController();
  final _priceController = TextEditingController();
  final _noteController = TextEditingController();
  final _timeController = TextEditingController();

  int? _selectedClientId;
  String? _selectedCategory;
  List<String> _photoPaths = [];

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const CategoriesRequested());

    if (widget.existingAppointment != null) {
      final appt = widget.existingAppointment!;
      _time = TimeOfDay.fromDateTime(appt.time);
      _clientNameController.text = appt.clientName;
      _clientPhoneController.text = appt.clientPhone ?? '';
      _priceController.text = appt.price?.toString() ?? '';
      _noteController.text = appt.note ?? '';
      _selectedClientId = appt.clientId;
      _selectedCategory = appt.category;
      _photoPaths = List.from(appt.photos);
      _timeController.text = DateFormat('HH:mm').format(appt.time);
    } else {
      _time = const TimeOfDay(hour: 12, minute: 0);
      _timeController.text = '12:00';
    }
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _clientPhoneController.dispose();
    _priceController.dispose();
    _noteController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && picked != _time) {
      setState(() {
        _time = picked;
      });
    }
  }

  void _showClientSelector() {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    String searchQuery = '';

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Выберите клиента'),
                content: SizedBox(
                  width: double.maxFinite,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Поиск по имени...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: theme.scaffold,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (value) {
                          setDialogState(() {
                            searchQuery = value.toLowerCase();
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      Flexible(
                        child: BlocBuilder<ClientsBloc, ClientsState>(
                          builder: (context, state) {
                            final filteredClients =
                                state.clients.where((client) {
                                  return client.name.toLowerCase().contains(
                                    searchQuery,
                                  );
                                }).toList();

                            if (filteredClients.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                child: Text(
                                  searchQuery.isEmpty
                                      ? 'Нет клиентов в базе'
                                      : 'Клиенты не найдены',
                                  style: textTheme.text.copyWith(
                                    color: theme.textPrimary.withOpacity(0.5),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              );
                            }
                            return ListView.separated(
                              shrinkWrap: true,
                              itemCount: filteredClients.length,
                              separatorBuilder:
                                  (_, __) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final client = filteredClients[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: theme.scaffold,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: theme.textPrimary.withOpacity(0.1),
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 4,
                                    ),
                                    title: Text(
                                      client.name,
                                      style: textTheme.subtitle.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: theme.textPrimary,
                                      ),
                                    ),
                                    subtitle:
                                        client.phone != null
                                            ? Text(
                                              client.phone!,
                                              style: textTheme.small.copyWith(
                                                color: theme.textPrimary
                                                    .withOpacity(0.6),
                                              ),
                                            )
                                            : null,
                                    onTap: () {
                                      Navigator.pop(context, client);
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Отмена'),
                  ),
                ],
              );
            },
          ),
    ).then((value) {
      if (value is ClientModel) {
        setState(() {
          _selectedClientId = value.id;
          _clientNameController.text = value.name;
          _clientPhoneController.text = value.phone ?? '';
          // Optionally append client note to appointment note? No, keep separate.
        });
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final timeParts = _timeController.text.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    final dateTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      hour,
      minute,
    );

    final price = double.tryParse(_priceController.text.replaceAll(',', '.'));

    if (widget.existingAppointment == null) {
      context.read<DayBloc>().add(
        AppointmentAdded(
          date: widget.selectedDate,
          time: dateTime,
          clientId: _selectedClientId,
          clientName: _clientNameController.text,
          clientPhone: _clientPhoneController.text,
          category: _selectedCategory,
          price: price,
          note: _noteController.text,
          photos: _photoPaths,
        ),
      );
      context.read<StatisticsBloc>().add(
        StatisticsMonthRequested(
          year: widget.selectedDate.year,
          month: widget.selectedDate.month,
        ),
      );
    } else {
      context.read<DayBloc>().add(
        AppointmentUpdated(
          id: widget.existingAppointment!.id,
          date: widget.selectedDate,
          time: dateTime,
          clientId: _selectedClientId,
          clientName: _clientNameController.text,
          clientPhone: _clientPhoneController.text,
          category: _selectedCategory,
          price: price,
          note: _noteController.text,
          photos: _photoPaths,
        ),
      );
      context.read<StatisticsBloc>().add(
        StatisticsMonthRequested(
          year: widget.selectedDate.year,
          month: widget.selectedDate.month,
        ),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Dialog(
      backgroundColor: theme.scaffold,
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existingAppointment == null
                    ? 'Новая запись'
                    : 'Редактирование записи',
                style: textTheme.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Time Picker
              Text(
                'Время',
                style: textTheme.subtitle.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TimePickerSpinnerWidget(
                init:
                    widget.existingAppointment?.time ??
                    DateTime(
                      widget.selectedDate.year,
                      widget.selectedDate.month,
                      widget.selectedDate.day,
                      12,
                      0,
                    ),
                theme: theme,
                textTheme: textTheme,
                controller: _timeController,
              ),
              const SizedBox(height: 16),

              // Client Selection
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _clientNameController,
                      decoration: const InputDecoration(
                        labelText: 'Имя клиента',
                        border: OutlineInputBorder(),
                      ),
                      validator:
                          (value) =>
                              value?.isEmpty == true ? 'Введите имя' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.person_search),
                    onPressed: _showClientSelector,
                    tooltip: 'Выбрать из базы',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _clientPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Телефон',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Category
              BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  final categories =
                      state.categories.map((c) => c.name).toList();

                  // Добавляем вариант "Без категории" в начало списка
                  final items = ['Без категории', ...categories];

                  final selected =
                      _selectedCategory != null &&
                              items.contains(_selectedCategory)
                          ? _selectedCategory!
                          : items.first;

                  return PillSpinnerDropdown<String>(
                    items: items,
                    value: selected,
                    labelBuilder: (val) => val,
                    onSelected: (val) {
                      setState(() {
                        _selectedCategory = val == 'Без категории' ? null : val;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Стоимость',
                  border: OutlineInputBorder(),
                  suffixText: '₽',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 16),

              // Note
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Заметка',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Photos
              // Note: Photos are tricky here because if we are adding a NEW appointment, we don't have an ID yet.
              // We might need to upload photos AFTER creating the appointment or send them with the create request.
              // I need to update DayEvent to accept photos.
              PhotoReportWidget(
                photoPaths: _photoPaths,
                onPhotosChanged: (paths) {
                  setState(() {
                    _photoPaths = paths;
                  });
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(onPressed: _save, child: const Text('Добавить')),
            ],
          ),
        ),
      ),
    );
  }
}

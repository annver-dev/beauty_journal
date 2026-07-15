import 'package:drift/drift.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/models/appointment_model.dart';
import 'package:focus/data/models/client_model.dart';
import 'package:focus/data/models/day_stat_model.dart';
import 'package:focus/data/models/month_stat_model.dart';
import 'package:focus/domain/repositories/appointment_repository.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppDatabase _db;

  AppointmentRepositoryImpl(this._db);

  @override
  Stream<List<AppointmentModel>> getAppointments(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final query = _db.select(_db.appointments).join([
      leftOuterJoin(
        _db.clients,
        _db.clients.id.equalsExp(_db.appointments.clientId),
      ),
    ])..where(_db.appointments.date.isBetweenValues(startOfDay, endOfDay));

    return query.watch().asyncMap((rows) async {
      final appts = <Appointment>[];
      final clients = <int, Client>{};
      for (final row in rows) {
        final appt = row.readTable(_db.appointments);
        appts.add(appt);
        final client = row.readTableOrNull(_db.clients);
        if (client != null) {
          clients[client.id] = client;
        }
      }
      final ids = appts.map((a) => a.id).toSet();
      final photosByAppt = <int, List<WorkPhoto>>{};
      if (ids.isNotEmpty) {
        final photos =
            await (_db.select(_db.workPhotos)
              ..where((t) => t.appointmentId.isIn(ids.toList()))).get();
        for (final p in photos) {
          final key = p.appointmentId;
          (photosByAppt[key] ??= []).add(p);
        }
      }
      return appts
          .map(
            (appointment) => AppointmentModel(
              id: appointment.id,
              date: appointment.date,
              time: appointment.time,
              clientId: appointment.clientId,
              clientName: appointment.clientName,
              clientPhone: appointment.clientPhone,
              category: appointment.category,
              price: appointment.price,
              note: appointment.note,
              client:
                  appointment.clientId != null &&
                          clients.containsKey(appointment.clientId!)
                      ? ClientModel(
                        id: clients[appointment.clientId!]!.id,
                        name: clients[appointment.clientId!]!.name,
                        phone: clients[appointment.clientId!]!.phone,
                        note: clients[appointment.clientId!]!.note,
                        createdAt: clients[appointment.clientId!]!.createdAt,
                      )
                      : null,
              photos:
                  (photosByAppt[appointment.id] ?? const [])
                      .map((p) => p.path)
                      .toList(),
            ),
          )
          .toList(growable: false);
    });
  }

  @override
  Future<MonthlyStatsModel> getMonthlyStats(int year, int month) async {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 0, 23, 59, 59);

    final appointments =
        await (_db.select(_db.appointments)..where(
          (t) => t.date.isBetweenValues(startOfMonth, endOfMonth),
        )).get();

    double totalIncome = 0;
    int totalClients = appointments.length;
    final categoryIncome = <String, double>{};
    final categoryHours = <String, int>{};

    for (final appt in appointments) {
      final price = appt.price ?? 0;
      totalIncome += price;

      if (appt.category != null && appt.category!.isNotEmpty) {
        final cat = appt.category!;
        categoryIncome[cat] = (categoryIncome[cat] ?? 0) + price;
        categoryHours[cat] = (categoryHours[cat] ?? 0) + 1;
      }
    }

    String? bestCategory;
    double bestCategoryIncome = 0;

    if (categoryIncome.isNotEmpty) {
      final sortedEntries =
          categoryIncome.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
      bestCategory = sortedEntries.first.key;
      bestCategoryIncome = sortedEntries.first.value;
    }

    final totalHours = totalClients;

    return MonthlyStatsModel(
      year: year,
      month: month,
      totalIncome: totalIncome,
      totalClients: totalClients,
      totalHours: totalHours,
      hoursByCategory: categoryHours,
      incomeByCategory: categoryIncome,
      bestCategory: bestCategory,
      bestCategoryIncome: bestCategoryIncome,
    );
  }

  @override
  Future<List<DayStatModel>> getDailyStats(int year, int month) async {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 0, 23, 59, 59);

    final appointments =
        await (_db.select(_db.appointments)..where(
          (t) => t.date.isBetweenValues(startOfMonth, endOfMonth),
        )).get();

    final days = <DateTime, DayStatModel>{};

    for (final appt in appointments) {
      final date = DateTime(appt.date.year, appt.date.month, appt.date.day);
      final price = appt.price ?? 0;

      if (days.containsKey(date)) {
        final current = days[date]!;
        days[date] = DayStatModel(
          date: date,
          income: current.income + price,
          clientCount: current.clientCount + 1,
        );
      } else {
        days[date] = DayStatModel(date: date, income: price, clientCount: 1);
      }
    }

    return days.values.toList();
  }

  @override
  Future<List<DayStatModel>> getBestDays(int year, int month) async {
    final days = await getDailyStats(year, month);
    final sortedDays =
        days.toList()..sort((a, b) => b.income.compareTo(a.income));
    return sortedDays.take(5).toList();
  }

  @override
  Future<void> createAppointment({
    required DateTime date,
    required DateTime time,
    int? clientId,
    required String clientName,
    String? clientPhone,
    String? category,
    double? price,
    String? note,
    List<String> photos = const [],
  }) async {
    await _db.transaction(() async {
      final id = await _db
          .into(_db.appointments)
          .insert(
            AppointmentsCompanion.insert(
              date: date,
              time: time,
              clientId: Value(clientId),
              clientName: clientName,
              clientPhone: Value(clientPhone),
              category: Value(category),
              price: Value(price),
              note: Value(note),
            ),
          );

      if (photos.isNotEmpty) {
        for (final path in photos) {
          await _db
              .into(_db.workPhotos)
              .insert(
                WorkPhotosCompanion.insert(
                  path: path,
                  createdAt: DateTime.now(),
                  appointmentId: id,
                  kind: const Value.absent(),
                ),
              );
        }
      }
    });
  }

  @override
  Future<void> updateAppointment({
    required int id,
    required DateTime date,
    required DateTime time,
    int? clientId,
    required String clientName,
    String? clientPhone,
    String? category,
    double? price,
    String? note,
    List<String> photos = const [],
  }) async {
    await _db.transaction(() async {
      await (_db.update(_db.appointments)..where((t) => t.id.equals(id))).write(
        AppointmentsCompanion(
          date: Value(date),
          time: Value(time),
          clientId: Value(clientId),
          clientName: Value(clientName),
          clientPhone: Value(clientPhone),
          category: Value(category),
          price: Value(price),
          note: Value(note),
        ),
      );

      // Delete existing photos for this appointment
      await (_db.delete(_db.workPhotos)
        ..where((t) => t.appointmentId.equals(id))).go();

      // Insert new photos
      if (photos.isNotEmpty) {
        for (final path in photos) {
          await _db
              .into(_db.workPhotos)
              .insert(
                WorkPhotosCompanion.insert(
                  path: path,
                  createdAt: DateTime.now(),
                  appointmentId: id,
                  kind: const Value.absent(),
                ),
              );
        }
      }
    });
  }

  @override
  Future<void> deleteAppointment(int id) async {
    await (_db.delete(_db.appointments)..where((t) => t.id.equals(id))).go();
  }
}

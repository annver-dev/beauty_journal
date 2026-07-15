import 'package:collection/collection.dart';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/data/models/work_day_model.dart';
import 'package:focus/data/models/work_photo_model.dart';
import 'package:focus/data/models/month_stat_model.dart';
import 'package:focus/domain/repositories/work_data.dart';

class DriftWorkDatasource implements WorkDatasource {
  DriftWorkDatasource(this._db);

  final AppDatabase _db;

  @override
  Future<void> deleteDay(int id) async {
    await (_db.delete(_db.appointments)
      ..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<void> deletePhoto(int photoId) async {
    final entry =
        await ((_db.select(_db.workPhotos)
          ..where((tbl) => tbl.id.equals(photoId))).getSingleOrNull());
    if (entry != null) {
      final path = entry.path;
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
    await ((_db.delete(_db.workPhotos)
      ..where((tbl) => tbl.id.equals(photoId))).go());
  }

  @override
  Future<WorkDayModel?> getDayByDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final nextDay = startOfDay.add(const Duration(days: 1));
    final query = _db.select(_db.appointments)..where(
      (tbl) =>
          tbl.date.isBiggerOrEqualValue(startOfDay) &
          tbl.date.isSmallerThanValue(nextDay),
    );
    final data = await query.getSingleOrNull();
    if (data == null) {
      return null;
    }
    final photos = await _photosForAppointmentIds({data.id});
    return _mapAppointment(data, photos[data.id] ?? const []);
  }

  @override
  Future<List<WorkDayModel>> getDays(int year, int month) async {
    final firstDay = DateTime(year, month);
    final firstDayNextMonth =
        (month == 12) ? DateTime(year + 1, 1) : DateTime(year, month + 1);

    final rows =
        await (_db.select(_db.appointments)
              ..where(
                (tbl) =>
                    tbl.date.isBiggerOrEqualValue(firstDay) &
                    tbl.date.isSmallerThanValue(firstDayNextMonth),
              )
              ..orderBy([(tbl) => OrderingTerm.desc(tbl.date)]))
            .get();

    if (rows.isEmpty) {
      return const [];
    }

    final photosMap = await _photosForAppointmentIds(
      rows.map((r) => r.id).toSet(),
    );
    return rows
        .map((data) => _mapAppointment(data, photosMap[data.id] ?? const []))
        .toList(growable: false);
  }

  @override
  Future<MonthlyStatsModel> getMonthlyStats(int year, int month) async {
    final days = await getDays(year, month);
    if (days.isEmpty) {
      return MonthlyStatsModel(
        year: year,
        month: month,
        totalIncome: 0,
        totalClients: 0,
        totalHours: 0,
      );
    }

    double totalIncome = 0;
    final categoryIncome = <String, double>{};
    int totalHours = 0;

    for (final d in days) {
      // In appointment mapping, dayRate holds the price
      final income = d.dayRate ?? 0.0;
      totalIncome += income;
      // Each appointment is treated as 1 hour (no duration stored)
      totalHours += 1;

      if (d.category != null && d.category!.isNotEmpty) {
        final cat = d.category!;
        categoryIncome[cat] = (categoryIncome[cat] ?? 0) + income;
      }
    }

    String? bestCategory;
    double bestCategoryIncome = 0;

    if (categoryIncome.isNotEmpty) {
      final sorted =
          categoryIncome.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
      final best = sorted.first;
      bestCategory = best.key;
      bestCategoryIncome = best.value;
    }

    return MonthlyStatsModel(
      year: year,
      month: month,
      totalIncome: totalIncome,
      totalClients: days.length,
      totalHours: totalHours,
      bestCategory: bestCategory,
      bestCategoryIncome: bestCategoryIncome,
    );
  }

  @override
  Future<List<WorkDayModel>> getBestDays(
    int year,
    int month, {
    int topCount = 3,
  }) async {
    final days = await getDays(year, month);
    if (days.isEmpty) return const [];

    final daysByIncome = List<WorkDayModel>.from(days)..sort((a, b) {
      final minutesA = a.endTime.difference(a.startTime).inMinutes;
      final hoursA = minutesA <= 0 ? 0.0 : minutesA / 60.0;
      final incomeA = a.dayRate ?? (hoursA * (a.hourlyRate ?? 0.0));

      final minutesB = b.endTime.difference(b.startTime).inMinutes;
      final hoursB = minutesB <= 0 ? 0.0 : minutesB / 60.0;
      final incomeB = b.dayRate ?? (hoursB * (b.hourlyRate ?? 0.0));

      return incomeB.compareTo(incomeA);
    });

    final limit = topCount <= 0 ? 3 : topCount;
    return daysByIncome.take(limit).toList(growable: false);
  }

  @override
  Future<void> insertOrUpdateDay(WorkDayModel day) async {}

  Future<Map<int, List<WorkPhotoModel>>> _photosForAppointmentIds(
    Set<int> appointmentIds,
  ) async {
    if (appointmentIds.isEmpty) {
      return const {};
    }
    final rows =
        await (_db.select(_db.workPhotos)..where(
          (tbl) => tbl.appointmentId.isIn(appointmentIds.toList()),
        )).get();

    final grouped = groupBy<WorkPhoto, int>(
      rows,
      (row) => row.appointmentId ?? 0,
    );

    return grouped.map((apptId, photoRows) {
      final ordered = List<WorkPhoto>.from(photoRows)..sort((a, b) {
        int rank(String? k) => k == 'before' ? 0 : 1;
        final r = rank(a.kind) - rank(b.kind);
        if (r != 0) return r;
        return a.createdAt.compareTo(b.createdAt);
      });
      return MapEntry(apptId, ordered.map(_mapPhoto).toList(growable: false));
    });
  }

  @override
  Future<List<WorkPhotoModel>> getAllPhotos() async {
    final rows = await _db.select(_db.workPhotos).get();
    return rows.map(_mapPhoto).toList(growable: false);
  }

  WorkDayModel _mapAppointment(Appointment data, List<WorkPhotoModel> photos) {
    return WorkDayModel(
      id: data.id,
      date: data.date,
      template: null,
      category: data.category,
      startTime: data.time,
      endTime: data.time.add(const Duration(hours: 1)),
      hourlyRate: null,
      dayRate: data.price,
      note: data.note,
      photos: photos,
    );
  }

  WorkPhotoModel _mapPhoto(WorkPhoto data) {
    return WorkPhotoModel(
      id: data.id,
      appointmentId: data.appointmentId ?? 0,
      path: data.path,
      createdAt: data.createdAt,
      kind: data.kind,
    );
  }

  @override
  Future<void> printAllData() async {}
}

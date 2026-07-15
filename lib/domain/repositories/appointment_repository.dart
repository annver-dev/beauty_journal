import 'package:focus/data/models/appointment_model.dart';
import 'package:focus/data/models/day_stat_model.dart';
import 'package:focus/data/models/month_stat_model.dart';

abstract class AppointmentRepository {
  Stream<List<AppointmentModel>> getAppointments(DateTime date);
  Future<MonthlyStatsModel> getMonthlyStats(int year, int month);
  Future<List<DayStatModel>> getBestDays(int year, int month);
  Future<List<DayStatModel>> getDailyStats(int year, int month);
  Future<void> createAppointment({
    required DateTime date,
    required DateTime time,
    int? clientId,
    required String clientName,
    String? clientPhone,
    String? category,
    double? price,
    String? note,
    List<String> photos,
  });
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
    List<String> photos,
  });
  Future<void> deleteAppointment(int id);
}

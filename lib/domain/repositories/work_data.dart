import 'package:focus/data/models/month_stat_model.dart';
import 'package:focus/data/models/work_day_model.dart';
import 'package:focus/data/models/work_photo_model.dart';

abstract class WorkDatasource {
  Future<List<WorkDayModel>> getDays(int year, int month);
  Future<WorkDayModel?> getDayByDate(DateTime date);
  Future<void> insertOrUpdateDay(WorkDayModel day);
  Future<void> deleteDay(int id);
  Future<void> deletePhoto(int photoId);
  Future<List<WorkPhotoModel>> getAllPhotos();
  Future<void> printAllData();
  Future<MonthlyStatsModel> getMonthlyStats(int year, int month);
  Future<List<WorkDayModel>> getBestDays(int year, int month, {int topCount});
}

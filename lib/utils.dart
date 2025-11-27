import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class Utils {
  static String formatearFecha(Timestamp fecha) {
    tz.initializeTimeZones();
    final utcDate = fecha.toDate().toUtc();
    final chile = tz.getLocation('America/Santiago');
    final chileTime = tz.TZDateTime.from(utcDate, chile);
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    return formatter.format(chileTime);
  }
  static DateTime guardarFecha(DateTime fechaHoraLocal) {
    tz.initializeTimeZones();
    final chile = tz.getLocation('America/Santiago');
    final fechaChile = tz.TZDateTime.from(fechaHoraLocal, chile);
    return fechaChile.toUtc();
  }
}

class TimeUtils {
  static bool _initialized = false;

  static void _init() {
    if (!_initialized) {
      tz.initializeTimeZones();
      _initialized = true;
    }
  }

  static tz.Location chileLocation() {
    _init();
    return tz.getLocation('America/Santiago');
  }

  static DateTime chileToday() {
    final loc = chileLocation();
    final nowChile = tz.TZDateTime.now(loc);
    return DateTime(nowChile.year, nowChile.month, nowChile.day);
  }

  static TimeOfDay chileNowTimeOfDay() {
    final loc = chileLocation();
    final nowChile = tz.TZDateTime.now(loc);
    return TimeOfDay(hour: nowChile.hour, minute: nowChile.minute);
  }
  
  static DateTime toUtcFromChile(DateTime date) {
    final loc = chileLocation();
    final chileDT = tz.TZDateTime(
      loc, date.year, date.month, date.day, date.hour, date.minute,
    );
    return chileDT.toUtc();
  }

  static DateTime chileNowDateTime() {
    final today = chileToday();
    final time = chileNowTimeOfDay();
    return DateTime(today.year, today.month, today.day, time.hour, time.minute);
  }
}

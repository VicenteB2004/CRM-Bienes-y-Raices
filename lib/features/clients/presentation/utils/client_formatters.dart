import 'package:intl/intl.dart';

final DateFormat _dateOnly = DateFormat('dd/MM/yyyy');
final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');

/// Formatea una fecha de calendario tal como llega del backend.
///
/// Para `birthDate` no se aplica conversión de zona horaria: es una fecha
/// de calendario (p. ej. `1990-05-20T00:00:00Z`) y `.toLocal()` la
/// desplazaría al día anterior según la zona del dispositivo.
String formatDateOnly(DateTime date) => _dateOnly.format(date);

/// Formatea una marca de tiempo UTC en la hora local del dispositivo.
///
/// Para `createdAt` siempre se convierte con `.toLocal()` antes de
/// mostrarla, porque representa un instante real, no una fecha de
/// calendario.
String formatDateTimeLocal(DateTime utc) => _dateTime.format(utc.toLocal());
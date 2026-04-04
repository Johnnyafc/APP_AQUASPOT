class TimeFormatter {
  /// Recibe el string crudo del PLC (ej: "7Hor:34 Min:9308Seg")
  /// y lo recalcula a un formato humano estándar "HH:mm:ss"
  static String normalizePLC_Time(String rawTime) {
    try {
      // Buscamos el patrón exacto. Usamos \s* para ignorar espacios basura
      final regex = RegExp(r'(\d+)\s*Hor:\s*(\d+)\s*Min:\s*(\d+)\s*Seg');
      final match = regex.firstMatch(rawTime);

      if (match != null) {
        // 1. Extraemos los valores crudos del string
        int hours = int.parse(match.group(1)!);
        int minutes = int.parse(match.group(2)!);
        int seconds = int.parse(match.group(3)!);

        // 2. La magia: Convertimos absolutamente todo a la unidad mínima (segundos)
        int totalSeconds = (hours * 3600) + (minutes * 60) + seconds;

        // 3. Recalculamos matemáticamente para evitar el desbordamiento (overflow)
        int finalH = totalSeconds ~/ 3600;
        int finalM = (totalSeconds % 3600) ~/ 60;
        int finalS = totalSeconds % 60;

        // 4. Formateamos inyectando ceros a la izquierda si es menor a 10 (ej: 07:05:09)
        return '${finalH.toString().padLeft(2, '0')}:${finalM.toString().padLeft(2, '0')}:${finalS.toString().padLeft(2, '0')}';
      }

      // Si el string no viene del PLC o ya está limpio, devolvemos lo que llegó
      return rawTime;
    } catch (e) {
      // Filtro de seguridad: si el parseo explota, devolvemos el texto original para no romper la UI
      return rawTime;
    }
  }
}

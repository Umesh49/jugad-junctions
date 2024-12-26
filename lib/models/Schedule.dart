class Schedule {
  final int? scheduleId;
  final int providerId;
  final DateTime availableDate;
  final String startTime;
  final String endTime;
  String status; // "available", "booked"
  final DateTime? createdAt;

  Schedule({
    this.scheduleId,
    required this.providerId,
    required this.availableDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.createdAt,
  });

  // Check if the time is within the start-end slot time range
  bool isWithinSlot(String time) {
    DateTime startDateTime = DateTime.parse(
        "${availableDate.toIso8601String().split("T")[0]} $startTime");
    DateTime endDateTime = DateTime.parse(
        "${availableDate.toIso8601String().split("T")[0]} $endTime");
    DateTime currentTime = DateTime.parse(
        "${availableDate.toIso8601String().split("T")[0]} $time");

    return currentTime.isAtSameMomentAs(startDateTime) ||
        (currentTime.isAfter(startDateTime) &&
            currentTime.isBefore(endDateTime));
  }

  // Method to check if a slot is available at a specific time
  bool isAvailableAtTime(String time) {
    return status == "available" && isWithinSlot(time);
  }

  // Mark this schedule as booked
  void bookSlot() {
    status = "booked";
  }

  // Get all available schedules for a provider for a specific date
  static List<Schedule> getAvailableSchedules(
      List<Schedule> allSchedules, DateTime date) {
    return allSchedules
        .where((schedule) =>
            schedule.availableDate.isAtSameMomentAs(date) &&
            schedule.status == "available")
        .toList();
  }
}

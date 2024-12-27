class Schedule {
  final int? scheduleId;
  final int providerId;
  final DateTime availableDate;
  final List<bool>
      slots; // 12 slots representing availability from 9 AM to 9 PM
  final DateTime? createdAt;

  // Constructor to initialize Schedule
  Schedule({
    this.scheduleId,
    required this.providerId,
    required this.availableDate,
    required this.slots,
    this.createdAt,
  });

  // Factory method to initialize the schedule with all slots unavailable
  factory Schedule.initialize(int providerId, DateTime date) {
    return Schedule(
      providerId: providerId,
      availableDate: date,
      slots: List<bool>.filled(12, false), // All slots initially unavailable
      createdAt: DateTime.now(),
    );
  }

  // Book a specific slot (by index)
  void bookSlot(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= slots.length) {
      throw Exception("Invalid slot index. Valid range: 0-11.");
    }
    if (slots[slotIndex]) {
      throw Exception("Slot already booked.");
    }
    slots[slotIndex] = true;
  }

  // Get all available slots (those that are false)
  List<int> getAvailableSlots() {
    return List.generate(slots.length, (index) => index)
        .where((index) => !slots[index]) // Collect unbooked slots
        .toList();
  }

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      scheduleId: json['scheduleId'],
      providerId: json['providerId'],
      availableDate: DateTime.parse(json['availableDate']),
      slots: (json['slots'] as List).map((slot) {
        return slot.toString().toLowerCase() ==
            'true'; // Convert "true"/"false" to boolean
      }).toList(),
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  // Convert Schedule instance to JSON map
  Map<String, dynamic> toJson() {
    return {
      'scheduleId': scheduleId,
      'providerId': providerId,
      'availableDate': availableDate.toIso8601String(),
      'slots': slots,
      'createdAt': createdAt?.toIso8601String(), // Handle null safely
    };
  }
}

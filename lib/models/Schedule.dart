class Schedule {
  final int? scheduleId;
  final int providerId;
  final DateTime availableDate;
  final List<bool> slots;
  final DateTime? createdAt;

  Schedule({
    this.scheduleId,
    required this.providerId,
    required this.availableDate,
    required this.slots,
    this.createdAt,
  });

  factory Schedule.initialize(int providerId, DateTime date) {
    return Schedule(
      providerId: providerId,
      availableDate: date,
      slots: List<bool>.filled(12, false),
      createdAt: DateTime.now(),
    );
  }

  void bookSlot(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= slots.length) {
      throw Exception("Invalid slot index. Valid range: 0-11.");
    }
    if (slots[slotIndex]) {
      throw Exception("Slot already booked.");
    }
    slots[slotIndex] = true;
  }

  List<int> getAvailableSlots() {
    return List.generate(slots.length, (index) => index)
        .where((index) => !slots[index])
        .toList();
  }

  factory Schedule.fromJson(Map<String, dynamic> json) {
    try {
      List<bool> parseSlots(dynamic slotsData) {
        if (slotsData is List) {
          return slotsData.map((slot) {
            if (slot is bool) return slot;
            return slot.toString().toLowerCase() == 'true';
          }).toList();
        }
        return List<bool>.filled(12, false);
      }

      return Schedule(
        scheduleId: json['scheduleId'] as int?,
        providerId: json['providerId'] as int? ?? 0,
        availableDate: DateTime.parse(json['availableDate'].toString()),
        slots: parseSlots(json['slots']),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'].toString())
            : null,
      );
    } catch (e) {
      print('Error parsing Schedule: $e');
      return Schedule.initialize(0, DateTime.now());
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'scheduleId': scheduleId,
      'providerId': providerId,
      'availableDate': availableDate.toIso8601String(),
      'slots': slots,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

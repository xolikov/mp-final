enum SlotPeriod { morning, afternoon, evening, unknown }

class TimeSlot {
  const TimeSlot({
    required this.time,
    required this.isAvailable,
    required this.period,
  });

  final String time;
  final bool isAvailable;
  final SlotPeriod period;

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    final rawPeriod = json['period'] as String?;
    SlotPeriod parsedPeriod = SlotPeriod.unknown;
    if (rawPeriod == 'morning') {
      parsedPeriod = SlotPeriod.morning;
    } else if (rawPeriod == 'afternoon') {
      parsedPeriod = SlotPeriod.afternoon;
    } else if (rawPeriod == 'evening') {
      parsedPeriod = SlotPeriod.evening;
    }
    return TimeSlot(
      time: json['time'] as String,
      isAvailable: json['isAvailable'] as bool,
      period: parsedPeriod,
    );
  }
}

class DaySlots {
  const DaySlots({
    required this.barberId,
    required this.date,
    required this.slotMinutes,
    required this.requiredMinutes,
    required this.slots,
  });

  final int barberId;
  final DateTime date;
  final int slotMinutes;
  final int requiredMinutes;
  final List<TimeSlot> slots;

  List<TimeSlot> byPeriod(SlotPeriod period) {
    return slots.where((s) => s.period == period).toList();
  }

  factory DaySlots.fromJson(Map<String, dynamic> json) {
    final rawSlots = (json['slots'] as List?) ?? const [];
    return DaySlots(
      barberId: (json['barberId'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
      slotMinutes: (json['slotMinutes'] as num).toInt(),
      requiredMinutes: (json['requiredMinutes'] as num).toInt(),
      slots: rawSlots
          .map((e) => TimeSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TypeSummary {
  const TypeSummary({required this.count, required this.revenue});

  final int count;
  final int revenue;

  TypeSummary operator +(TypeSummary other) => TypeSummary(
        count: count + other.count,
        revenue: revenue + other.revenue,
      );
}

class DailyReport {
  const DailyReport({
    required this.date,
    required this.mobil,
    required this.motor,
  });

  final DateTime date;
  final TypeSummary mobil;
  final TypeSummary motor;

  int get totalRevenue => mobil.revenue + motor.revenue;
  int get totalVehicles => mobil.count + motor.count;
}

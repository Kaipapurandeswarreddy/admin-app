class SurchargeSettings {
  SurchargeSettings({
    required this.emergencyPct,
    required this.nightPct,
  });

  double emergencyPct;
  double nightPct;

  static SurchargeSettings defaults() => SurchargeSettings(emergencyPct: 50, nightPct: 20);

  static SurchargeSettings fromJSON(Map<String, dynamic> json) => SurchargeSettings(
        emergencyPct: (json['emergency_pct'] as num?)?.toDouble() ?? 50,
        nightPct: (json['night_pct'] as num?)?.toDouble() ?? 20,
      );

  Map<String, dynamic> toJSON() => {
        'emergency_pct': emergencyPct,
        'night_pct': nightPct,
      };
}

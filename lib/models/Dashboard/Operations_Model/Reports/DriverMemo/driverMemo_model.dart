// class Duty {
//   final String dutyId;
//   final String dutyName;
//   final String shift;
//   final String depot;
//   final String reportTime;
//   final String scheduledDeparture;
//   final String actualDeparture;
//   final String scheduledArrival;
//   final String actualArrival;
//   final String Departure_status;
//   final String Arrival_status;
//   final String Totalduration;
//   final int ScheduleKM;
//   final int SOCconsumed;
//   final double totalBatteryConsumed;
//   final int missedKM;
//   final String missedReason;
//   final String trafficChallan;
//   final int penaltyCount;
//   final int totalTrips;
//   final double odometerKm;
//   final String batteryPerKm;
//   final int overspeedCount;
//   final Driver driver;
//   final Conductor conductor;
//   final Bus bus;
//   final List<Trip> trips;
//
//   Duty({
//     required this.dutyId,
//     required this.dutyName,
//     required this.shift,
//     required this.depot,
//     required this.reportTime,
//     required this.scheduledDeparture,
//     required this.actualDeparture,
//     required this.scheduledArrival,
//     required this.actualArrival,
//     required this.Departure_status,
//     required this.Arrival_status,
//     required this.Totalduration,
//     required this.ScheduleKM,
//     required this.SOCconsumed,
//     required this.totalBatteryConsumed,
//     required this.missedKM,
//     required this.missedReason,
//     required this.trafficChallan,
//     required this.penaltyCount,
//     required this.totalTrips,
//     required this.odometerKm,
//     required this.batteryPerKm,
//     required this.overspeedCount,
//     required this.driver,
//     required this.conductor,
//     required this.bus,
//     required this.trips,
//   });
//
//   // factory Duty.fromJson(Map<String, dynamic> json) {
//   //   return Duty(
//   //     dutyId: json['duty_id'].toString(),
//   //     dutyName: json['duty_name'] ?? '',
//   //     shift: json['shift'] ?? '',
//   //     depot: json['depot'] ?? '',
//   //     reportTime: json['report_time'] ?? '',
//   //     scheduledDeparture: json['scheduled_departure'] ?? '',
//   //     actualDeparture: json['actual_departure'] ?? '',
//   //     scheduledArrival: json['scheduled_arrival'] ?? '',
//   //     actualArrival: json['actual_arrival'] ?? '',
//   //     Departure_status: json['departure_status'] ?? '',
//   //     Arrival_status: json['arrival_status'] ?? '',
//   //     Totalduration: json['duration'] ?? '',
//   //     ScheduleKM: json['scheduled_km'] ?? '',
//   //     SOCconsumed: json['soc_consumed'] ?? '',
//   //     totalBatteryConsumed: double.tryParse(json['battery_consumption_kwh'].toString()) ?? 0.0,
//   //     missedKM: json['missed_km'] ?? '',
//   //     missedReason: json['missed_reason'] ?? '',
//   //     trafficChallan: json['traffic_challan'] ?? '',
//   //     penaltyCount: json['penalty_count'] ?? '',
//   //     totalTrips: _toInt(json['total_trips']),
//   //     odometerKm: _toDouble(json['odometer_km']),
//   //     batteryPerKm: json['battery_per_km']?.toString() ?? '',
//   //     overspeedCount: _toInt(json['overspeed_count']),
//   //     driver: Driver.fromJson(json['driver'] ?? {}),
//   //     conductor: Conductor.fromJson(json['conductor'] ?? {}),
//   //     bus: Bus.fromJson(json['bus'] ?? {}),
//   //     trips: (json['trips'] as List<dynamic>? ?? [])
//   //         .map((e) => Trip.fromJson(e))
//   //         .toList(),
//   //   );
//   // }
//
//   factory Duty.fromJson(Map<String, dynamic> json) {
//     return Duty(
//       dutyId: json['duty_id'].toString(),
//       dutyName: json['duty_name'] ?? '',
//       shift: json['shift'] ?? '',
//       depot: json['depot'] ?? '',
//       reportTime: json['report_time'] ?? '',
//       scheduledDeparture: json['scheduled_departure'] ?? '',
//       actualDeparture: json['actual_departure'] ?? '',
//       scheduledArrival: json['scheduled_arrival'] ?? '',
//       actualArrival: json['actual_arrival'] ?? '',
//       Departure_status: json['departure_status'] ?? '',
//       Arrival_status: json['arrival_status'] ?? '',
//       Totalduration: json['duration'] ?? '',
//       ScheduleKM: _toInt(json['scheduled_km']),
//       SOCconsumed: _toInt(json['soc_consumed']),
//       totalBatteryConsumed: _toDouble(json['battery_consumption_kwh']),
//       missedKM: _toInt(json['missed_km']),
//       missedReason: json['missed_reason']?.toString() ?? '',
//       trafficChallan: json['traffic_challan']?.toString() ?? '',
//       penaltyCount: _toInt(json['penalty_count']),
//       totalTrips: _toInt(json['total_trips']),
//       odometerKm: _toDouble(json['odometer_km']),
//       batteryPerKm: json['battery_per_km']?.toString() ?? '',
//       overspeedCount: _toInt(json['overspeed_count']),
//       driver: Driver.fromJson(json['driver'] ?? {}),
//       conductor: Conductor.fromJson(json['conductor'] ?? {}),
//       bus: Bus.fromJson(json['bus'] ?? {}),
//       trips: (json['trips'] as List<dynamic>? ?? [])
//           .map((e) => Trip.fromJson(e))
//           .toList(),
//     );
//   }
//
//
//   static int _toInt(dynamic val) => int.tryParse(val.toString()) ?? 0;
//   static double _toDouble(dynamic val) => double.tryParse(val.toString()) ?? 0.0;
// }

class Duty {
  final String dutyId;
  final String dutyName;
  final String depotName;
  final String shift;
  final String depot;
  final String reportTime;
  final String scheduledDeparture;
  final String actualDeparture;
  final String scheduledArrival;
  final String actualArrival;
  final String Departure_status;
  final String Arrival_status;
  final String Totalduration;
  final double ScheduleKM;
  final double SOCconsumed;
  final double totalBatteryConsumed;
  final double kwh;
  final double missedKM;
  final String missedReason;
  final String trafficChallan;
  final int penaltyCount;
  final int totalTrips;
  final double odometerKm;
  final String? batteryPerKm;
  final String? batteryPerSoc;
  final String? ChargingSocConsumed;
  final int overspeedCount;
  final Driver driver;
  final Conductor conductor;
  final Bus bus;
  final List<Trip> trips;

  Duty({
    required this.dutyId,
    required this.dutyName,
    required this.shift,
    required this.depot,
    required this.depotName,
    required this.reportTime,
    required this.scheduledDeparture,
    required this.actualDeparture,
    required this.scheduledArrival,
    required this.actualArrival,
    required this.Departure_status,
    required this.Arrival_status,
    required this.Totalduration,
    required this.ScheduleKM,
    required this.SOCconsumed,
    required this.totalBatteryConsumed,
    required this.kwh,
    required this.missedKM,
    required this.missedReason,
    required this.trafficChallan,
    required this.penaltyCount,
    required this.totalTrips,
    required this.odometerKm,
    required this.batteryPerKm,
    required this.batteryPerSoc,
    required this.ChargingSocConsumed,
    required this.overspeedCount,
    required this.driver,
    required this.conductor,
    required this.bus,
    required this.trips,
  });

  factory Duty.fromJson(Map<String, dynamic> json) {
    try {
      return Duty(
        dutyId: _safeString(json['duty_id']),
        dutyName: _safeString(json['duty_name']),
        shift: _safeString(json['shift']),
        depot: _safeString(json['depot']),
        depotName: _safeString(json['depot_name']),
        reportTime: _safeString(json['report_time']),
        scheduledDeparture: _safeString(json['scheduled_departure']),
        actualDeparture: _safeString(json['actual_departure']),
        scheduledArrival: _safeString(json['scheduled_arrival']),
        actualArrival: _safeString(json['actual_arrival']),
        Departure_status: _safeString(json['departure_status']),
        Arrival_status: _safeString(json['arrival_status']),
        Totalduration: _safeString(json['duration']),
        ScheduleKM: _toDouble(json['scheduled_km']),
        SOCconsumed: _toDouble(json['soc_consumed']),
        totalBatteryConsumed: _toDouble(json['battery_consumption_kwh']),
        kwh: _toDouble(json['kwh_charged']),
        missedKM: _toDouble(json['missed_km']),
        missedReason: _safeString(json['missed_reason']),
        trafficChallan: _safeString(json['traffic_challan']),
        penaltyCount: _toInt(json['penalty_count']),
        totalTrips: _toInt(json['total_trips']),
        odometerKm: _toDouble(json['odometer_km']),
        batteryPerKm: _safeString(json['battery_per_km']),
        batteryPerSoc: _safeString(json['battery_per_soc']),
        ChargingSocConsumed: _safeString(json['soc_diff_percent']),
        overspeedCount: _toInt(json['overspeed_count']),
        driver: Driver.fromJson(json['driver'] ?? {}),
        conductor: Conductor.fromJson(json['conductor'] ?? {}),
        bus: Bus.fromJson(json['bus'] ?? {}),
        trips: (json['trips'] as List<dynamic>? ?? [])
            .map((e) => Trip.fromJson(e))
            .toList(),
      );
    } catch (e, stackTrace) {
      print("❌ Error parsing duty: $e");
      print("🪵 Stack trace: $stackTrace");
      print("🧾 Data: $json");
      rethrow;
    }
  }

  static String _safeString(dynamic val) => val?.toString().trim() ?? '';
  static int _toInt(dynamic val) => int.tryParse(val.toString()) ?? 0;
  static double _toDouble(dynamic val) => double.tryParse(val.toString()) ?? 0.0;
}



class Driver {
  final String id;
  final String name;
  final String code;

  Driver({
    required this.id,
    required this.name,
    required this.code,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      code: json['code'].toString(),
    );
  }
}

class Conductor {
  final String id;
  final String name;
  final String tokenNo;

  Conductor({
    required this.id,
    required this.name,
    required this.tokenNo,
  });

  factory Conductor.fromJson(Map<String, dynamic> json) {
    return Conductor(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      tokenNo: json['token_no'].toString(),
    );
  }
}

class Bus {
  final String busNo;
  final String type;
  final String code;

  Bus({
    required this.busNo,
    required this.type,
    required this.code,
  });

  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      busNo: json['bus_no'] ?? '',
      type: json['type'] ?? '',
      code: json['code'].toString(),
    );
  }
}

class OverspeedAlert {
  final String timestamp;
  final String location;
  final String address;

  OverspeedAlert({
    required this.timestamp,
    required this.location,
    required this.address,
  });

  factory OverspeedAlert.fromJson(Map<String, dynamic> json) {
    return OverspeedAlert(
      timestamp: json['timestamp'] ?? '',
      location: json['location'] ?? '',
      address: json['address'] ?? '',
    );
  }
}



class Trip {
  final int sno;
  final String tripName;
  final String departure;
  final String actDeparture;
  final String arrival;
  final String actArrival;
  final String gpsKm;
  final String scheduledKm;
  final double gpsOdoMeter;
  final double missedKm;
  final bool isTripMissed;
  final double approvedKm;
  final int totalStoppages;
  final int coveredStoppages;
  final String delayDeparture;
  final String delayArrival;
  final String tripRemark;
  final String halt;
  final int missedBusStopCount;
  final String routeCode;
  final String routeType;
  final int overspeedCount;
  final List<OverspeedAlert> overspeedAlerts;


  Trip({
    required this.sno,
    required this.tripName,
    required this.departure,
    required this.actDeparture,
    required this.arrival,
    required this.actArrival,
    required this.gpsKm,
    required this.scheduledKm,
    required this.gpsOdoMeter,
    required this.missedKm,
    required this.isTripMissed,
    required this.approvedKm,
    required this.totalStoppages,
    required this.coveredStoppages,
    required this.delayDeparture,
    required this.delayArrival,
    required this.tripRemark,
    required this.halt,
    required this.missedBusStopCount,
    required this.routeCode,
    required this.routeType,
    required this.overspeedCount,
    required this.overspeedAlerts,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      sno: int.tryParse(json['sno'].toString()) ?? 0,
      tripName: json['trip_name'] ?? '',
      departure: json['departure'] ?? '',
      actDeparture: json['act_departure'] ?? '',
      arrival: json['arrival'] ?? '',
      actArrival: json['act_arrival'] ?? '',
      gpsKm: json['gps_km']?.toString() ?? '0 Km',
      scheduledKm: json['scheduled_km']?.toString() ?? '0',
      gpsOdoMeter: double.tryParse(json['gps_odo_meter']?.toString() ?? '0') ?? 0.0,
      missedKm: double.tryParse(json['missed_km']?.toString() ?? '0') ?? 0.0,
      isTripMissed: json['is_trip_missed'] == 1,
      approvedKm: double.tryParse(json['approved_km']?.toString() ?? '0') ?? 0.0,
      totalStoppages: int.tryParse(json['total_stoppages']?.toString() ?? '0') ?? 0,
      coveredStoppages: int.tryParse(json['covered_stoppages']?.toString() ?? '0') ?? 0,
      delayDeparture: json['delayDeparture']?.toString() ?? '',
      delayArrival: json['delayArrival']?.toString() ?? '',
      tripRemark: json['trip_remark']?.toString() ?? '',
      // halt: int.tryParse(json['halt']?.toString() ?? '0') ?? 0,
      halt: json['halt']?.toString() ?? '',
      missedBusStopCount: int.tryParse(json['missed_bustop_count']?.toString() ?? '0') ?? 0,
      routeCode: json['route_code']?.toString() ?? '',
      routeType: json['route_type']?.toString() ?? '',
      overspeedCount: int.tryParse(json['overspeed_count']?.toString() ?? '0') ?? 0,
      overspeedAlerts: (json['overspeed_alerts'] as List<dynamic>? ?? [])
          .map((e) => OverspeedAlert.fromJson(e))
          .toList(),

    );
  }

}



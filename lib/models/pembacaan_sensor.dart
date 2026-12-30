import 'package:hive/hive.dart';

class PembacaanSensor {
  final int id;
  final String jenisSensor;
  final double nilai;
  final String lokasiPos;
  final DateTime waktu;

  const PembacaanSensor({
    required this.id,
    required this.jenisSensor,
    required this.nilai,
    required this.lokasiPos,
    required this.waktu,
  });

  PembacaanSensor copyWith({
    int? id,
    String? jenisSensor,
    double? nilai,
    String? lokasiPos,
    DateTime? waktu,
  }) {
    return PembacaanSensor(
      id: id ?? this.id,
      jenisSensor: jenisSensor ?? this.jenisSensor,
      nilai: nilai ?? this.nilai,
      lokasiPos: lokasiPos ?? this.lokasiPos,
      waktu: waktu ?? this.waktu,
    );
  }
}

class PembacaanSensorAdapter extends TypeAdapter<PembacaanSensor> {
  @override
  final int typeId = 1;

  @override
  PembacaanSensor read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{
      for (var index = 0; index < fieldCount; index++)
        reader.readByte(): reader.read(),
    };

    return PembacaanSensor(
      id: fields[0] as int,
      jenisSensor: fields[1] as String,
      nilai: (fields[2] as num).toDouble(),
      lokasiPos: fields[3] as String,
      waktu: DateTime.parse(fields[4] as String),
    );
  }

  @override
  void write(BinaryWriter writer, PembacaanSensor object) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(object.id)
      ..writeByte(1)
      ..write(object.jenisSensor)
      ..writeByte(2)
      ..write(object.nilai)
      ..writeByte(3)
      ..write(object.lokasiPos)
      ..writeByte(4)
      ..write(object.waktu.toIso8601String());
  }
}

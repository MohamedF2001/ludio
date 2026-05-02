// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'downloaded_book_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DownloadedBookModelAdapter extends TypeAdapter<DownloadedBookModel> {
  @override
  final int typeId = 1;

  @override
  DownloadedBookModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DownloadedBookModel(
      bookId: fields[0] as int,
      localPath: fields[1] as String,
      downloadedAt: fields[2] as DateTime,
      fileSizeBytes: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, DownloadedBookModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.bookId)
      ..writeByte(1)
      ..write(obj.localPath)
      ..writeByte(2)
      ..write(obj.downloadedAt)
      ..writeByte(3)
      ..write(obj.fileSizeBytes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DownloadedBookModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

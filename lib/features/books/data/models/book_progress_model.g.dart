// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_progress_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BookProgressModelAdapter extends TypeAdapter<BookProgressModel> {
  @override
  final int typeId = 0;

  @override
  BookProgressModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BookProgressModel(
      bookId: fields[0] as int,
      currentPage: fields[1] as int,
      totalPages: fields[2] as int,
      lastReadAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BookProgressModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.bookId)
      ..writeByte(1)
      ..write(obj.currentPage)
      ..writeByte(2)
      ..write(obj.totalPages)
      ..writeByte(3)
      ..write(obj.lastReadAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookProgressModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

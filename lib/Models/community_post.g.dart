// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_post.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CommunityPostAdapter extends TypeAdapter<CommunityPost> {
  @override
  final int typeId = 2;

  @override
  CommunityPost read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CommunityPost(
      id: fields[0] as String?,
      content: fields[1] as String,
      userName: fields[2] as String,
      timestamp: fields[3] as DateTime,
      likes: fields[4] as int,
      comments: (fields[5] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, CommunityPost obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.userName)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.likes)
      ..writeByte(5)
      ..write(obj.comments);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommunityPostAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

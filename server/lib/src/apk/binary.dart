import 'dart:typed_data';

/// Why a file was not accepted as an APK.
final class ApkException implements Exception {
  const ApkException(this.message);

  final String message;

  @override
  String toString() => message;
}

const damaged = ApkException('The file is damaged or not an APK.');

/// Reads little-endian values, refusing to go past the end.
class Reader {
  Reader(this._bytes, [this.position = 0]);

  final Uint8List _bytes;
  int position;

  int get remaining => _bytes.length - position;
  bool get isAtEnd => remaining <= 0;

  Uint8List take(int length) {
    if (length < 0 || length > remaining) throw damaged;
    final part = Uint8List.sublistView(_bytes, position, position + length);
    position += length;
    return part;
  }

  ByteData _data(int length) => ByteData.sublistView(take(length));

  int u8() => _data(1).getUint8(0);
  int u16() => _data(2).getUint16(0, Endian.little);
  int u32() => _data(4).getUint32(0, Endian.little);

  int u64() {
    final value = _data(8).getUint64(0, Endian.little);
    if (value < 0) throw damaged;
    return value;
  }

  /// A block that starts with its 4-byte length.
  Uint8List prefixed() => take(u32());

  /// The length-prefixed blocks inside one length-prefixed block.
  List<Uint8List> prefixedList() {
    final inner = Reader(prefixed());
    return [for (; !inner.isAtEnd;) inner.prefixed()];
  }
}

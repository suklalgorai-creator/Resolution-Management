import 'dart:convert';
import 'dart:typed_data';

/// Pure-Dart FIPS 180-4 SHA-256 digest and length-prefixed canonical tuple
/// encoder so IDs and fingerprints remain deterministic across processes and
/// releases without introducing an external hashing dependency.
abstract final class NotificationDigest {
  static const List<int> _initialHash = <int>[
    0x6a09e667,
    0xbb67ae85,
    0x3c6ef372,
    0xa54ff53a,
    0x510e527f,
    0x9b05688c,
    0x1f83d9ab,
    0x5be0cd19,
  ];

  static const List<int> _roundConstants = <int>[
    0x428a2f98,
    0x71374491,
    0xb5c0fbcf,
    0xe9b5dba5,
    0x3956c25b,
    0x59f111f1,
    0x923f82a4,
    0xab1c5ed5,
    0xd807aa98,
    0x12835b01,
    0x243185be,
    0x550c7dc3,
    0x72be5d74,
    0x80deb1fe,
    0x9bdc06a7,
    0xc19bf174,
    0xe49b69c1,
    0xefbe4786,
    0x0fc19dc6,
    0x240ca1cc,
    0x2de92c6f,
    0x4a7484aa,
    0x5cb0a9dc,
    0x76f988da,
    0x983e5152,
    0xa831c66d,
    0xb00327c8,
    0xbf597fc7,
    0xc6e00bf3,
    0xd5a79147,
    0x06ca6351,
    0x14292967,
    0x27b70a85,
    0x2e1b2138,
    0x4d2c6dfc,
    0x53380d13,
    0x650a7354,
    0x766a0abb,
    0x81c2c92e,
    0x92722c85,
    0xa2bfe8a1,
    0xa81a664b,
    0xc24b8b70,
    0xc76c51a3,
    0xd192e819,
    0xd6990624,
    0xf40e3585,
    0x106aa070,
    0x19a4c116,
    0x1e376c08,
    0x2748774c,
    0x34b0bcb5,
    0x391c0cb3,
    0x4ed8aa4a,
    0x5b9cca4f,
    0x682e6ff3,
    0x748f82ee,
    0x78a5636f,
    0x84c87814,
    0x8cc70208,
    0x90befffa,
    0xa4506ceb,
    0xbef9a3f7,
    0xc67178f2,
  ];

  /// Encodes ordered [fields] with explicit UTF-8 byte lengths so delimiters
  /// inside any field value cannot cause ambiguity across tuple boundaries.
  static Uint8List encodeCanonicalTuple(List<String> fields) {
    final builder = BytesBuilder(copy: false);
    for (final field in fields) {
      final bytes = utf8.encode(field);
      builder.add(utf8.encode('${bytes.length}:'));
      builder.add(bytes);
      builder.addByte(0x7c); // '|'
    }
    return builder.takeBytes();
  }

  /// Computes the 32-byte SHA-256 digest of [input].
  static Uint8List sha256Bytes(List<int> input) {
    final bitLength = input.length * 8;
    final paddedLength = ((input.length + 9 + 63) ~/ 64) * 64;
    final padded = Uint8List(paddedLength);
    padded.setRange(0, input.length, input);
    padded[input.length] = 0x80;

    final lengthData = ByteData.sublistView(padded, paddedLength - 8);
    lengthData.setUint32(
      0,
      (bitLength ~/ 0x100000000) & 0xffffffff,
      Endian.big,
    );
    lengthData.setUint32(4, bitLength & 0xffffffff, Endian.big);

    final hash = Uint32List.fromList(_initialHash);
    final schedule = Uint32List(64);
    final blockView = ByteData.sublistView(padded);

    for (var offset = 0; offset < paddedLength; offset += 64) {
      for (var i = 0; i < 16; i++) {
        schedule[i] = blockView.getUint32(offset + i * 4, Endian.big);
      }
      for (var i = 16; i < 64; i++) {
        final s0 =
            _rotr(schedule[i - 15], 7) ^
            _rotr(schedule[i - 15], 18) ^
            (schedule[i - 15] >>> 3);
        final s1 =
            _rotr(schedule[i - 2], 17) ^
            _rotr(schedule[i - 2], 19) ^
            (schedule[i - 2] >>> 10);
        schedule[i] =
            (schedule[i - 16] + s0 + schedule[i - 7] + s1) & 0xffffffff;
      }

      var a = hash[0];
      var b = hash[1];
      var c = hash[2];
      var d = hash[3];
      var e = hash[4];
      var f = hash[5];
      var g = hash[6];
      var h = hash[7];

      for (var i = 0; i < 64; i++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 =
            (h + s1 + ch + _roundConstants[i] + schedule[i]) & 0xffffffff;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      hash[0] = (hash[0] + a) & 0xffffffff;
      hash[1] = (hash[1] + b) & 0xffffffff;
      hash[2] = (hash[2] + c) & 0xffffffff;
      hash[3] = (hash[3] + d) & 0xffffffff;
      hash[4] = (hash[4] + e) & 0xffffffff;
      hash[5] = (hash[5] + f) & 0xffffffff;
      hash[6] = (hash[6] + g) & 0xffffffff;
      hash[7] = (hash[7] + h) & 0xffffffff;
    }

    final output = Uint8List(32);
    final outView = ByteData.sublistView(output);
    for (var i = 0; i < 8; i++) {
      outView.setUint32(i * 4, hash[i], Endian.big);
    }
    return output;
  }

  /// Returns the lowercase hexadecimal SHA-256 digest of [input].
  static String sha256Hex(List<int> input) {
    final bytes = sha256Bytes(input);
    final buffer = StringBuffer();
    for (final byte in bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  /// Returns `true` if [value] contains ASCII control characters (`0x00..0x1F`,
  /// `0x7F`).
  static bool containsControlCharacters(String value) {
    for (final unit in value.codeUnits) {
      if (unit < 0x20 || unit == 0x7f) {
        return true;
      }
    }
    return false;
  }

  static int _rotr(int value, int shift) =>
      ((value >>> shift) | (value << (32 - shift))) & 0xffffffff;
}

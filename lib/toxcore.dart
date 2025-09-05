import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'ffi/generated/toxcore.ffi.dart';
import 'dart:io' show Platform;

class ToxDart {
  static ToxFfi bindings = ToxFfi(Platform.isAndroid || Platform.isLinux ? DynamicLibrary.open('libtoxcore.so') : DynamicLibrary.process());
  late Pointer<Tox> tox = nullptr;

  ToxDart() {
    Pointer<UnsignedInt> tox_err_new = nullptr;
    Pointer<Tox_Options> tox_options = nullptr;
    tox = bindings.tox_new(tox_options, tox_err_new);
    // if (tox_err_new.value != 0) {
    //   throw Exception('Failed to create Tox instance. Error code: ${tox_err_new.value}');
    // }
  }

  void setName(String name) {
    Pointer<Uint8> convertedName = _convertStringToPointer(name);
    Pointer<UnsignedInt> errorMsg = nullptr;
    bindings.tox_self_set_name(tox, convertedName, name.length, errorMsg);
  }

  String getName() {
    int length = bindings.tox_self_get_name_size(tox);
    Pointer<Uint8> name = calloc(length);
    bindings.tox_self_get_name(tox, name);
    return _convertPointerToString(name);
  }

  Pointer<Uint8> _convertStringToPointer(String str) {
    return str.toNativeUtf8().cast<Uint8>();
  }

  String _convertPointerToString(Pointer<Uint8> ptr) {
    return ptr.cast<Utf8>().toDartString();
  }
}

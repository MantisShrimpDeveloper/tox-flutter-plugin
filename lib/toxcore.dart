import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'ffi/generated/toxcore.ffi.dart';
import 'dart:io' show Platform;
import 'package:logging/logging.dart';
import 'package:convert/convert.dart';

class ToxDart {
  static final log = Logger('ToxDart');
  static ToxFfi bindings = ToxFfi(Platform.isAndroid || Platform.isLinux ? DynamicLibrary.open('libtoxcore.so') : DynamicLibrary.process());
  late Pointer<Tox> tox = nullptr;

  ToxDart() {
    // create new instance of tox
    Pointer<UnsignedInt> tox_err_new = calloc<UnsignedInt>();
    Pointer<Tox_Options> tox_options = nullptr; // Use default options
    tox = bindings.tox_new(tox_options, tox_err_new);
    if (tox_err_new.value != 0) {
      Pointer<Char> errorMessagePtr = bindings.tox_err_new_to_string(Tox_Err_New.fromValue(tox_err_new.value));
      String errorMessage = _convertCharPointerToString(errorMessagePtr);
      log.info("Failed to create new Tox instance - error message: $errorMessage");
      throw Exception('Failed to create Tox instance. error message: $errorMessage');
    }
    log.info("Created new Tox instance");
    calloc.free(tox_err_new);
  }

  void bootstrap() {
    // Add some bootstrap nodes from https://nodes.tox.chat/
    bootstrapHelper("205.185.115.131", 53, "3091C6BEB2A993F1C6300C16549FABA67098FF3D62C6D253828B531470B53D68");
    bootstrapHelper("tox.abilinski.com", 33445, "10C00EB250C3233E343E2AEBA07115A5C28920E9C8D29492F6D00B29049EDC7E");
    bootstrapHelper("tox.kurnevsky.net", 33445, "82EF82BA33445A1F91A7DB27189ECFC0C013E06E3DA71F588ED692BED625EC23");
  }

  void bootstrapHelper(String host, int port, String hexKey) {
    // convert host to Pointer<Char>
    Pointer<Char> hostPtr = _convertStringToCharPointer(host);
    // convert publicKey to Pointer<Uint8>
    Pointer<Uint8> publicKey = calloc<Uint8>(32);
    publicKey = _convertHexStringToPointer(hexKey, publicKey);

    Pointer<UnsignedInt> tox_err_bootstrap = calloc<UnsignedInt>();
    bool success = bindings.tox_bootstrap(tox, hostPtr, port, publicKey, tox_err_bootstrap);

    int error = tox_err_bootstrap.value;
    log.info("bootstrapped - error: $error, success: $success");

    calloc.free(publicKey);
    calloc.free(tox_err_bootstrap);
  }

  static void connectionStatusChange(Pointer<Tox> tox, int status, Pointer<Void> userData) {
    log.info("Connection status changed: $status");
  }

  void setCallbackForConnectionStatusChange() {
    bindings.tox_callback_self_connection_status(tox, Pointer.fromFunction(connectionStatusChange));
  }

  void iterate() {
    bindings.tox_iterate(tox, nullptr);
  }

  int getIterationInterval() {
    return bindings.tox_iteration_interval(tox);
  }

  void setName(String name) {
    Pointer<Uint8> convertedName = _convertStringToUint8Pointer(name);
    Pointer<UnsignedInt> error = calloc<UnsignedInt>();
    bindings.tox_self_set_name(tox, convertedName, name.length, error);
    if (error.value != 0) {
      Pointer<Char> errorMessagePtr = bindings.tox_err_set_info_to_string(Tox_Err_Set_Info.fromValue(error.value));
      String errorMessage = _convertCharPointerToString(errorMessagePtr);
      log.info("Failed to set name - error message: $errorMessage");
      throw Exception('Failed to set name. error message: $errorMessage');
    }
    calloc.free(convertedName);
    calloc.free(error);
  }

  String getName() {
    int length = bindings.tox_self_get_name_size(tox);
    Pointer<Uint8> name = calloc(length);
    bindings.tox_self_get_name(tox, name);
    String result = _convertPointerToString(name);
    calloc.free(name);
    return result;
  }

  int sendFriendRequest(String address, String message) {
    Pointer<Uint8> addressPtr = calloc<Uint8>(32);
    addressPtr = _convertHexStringToPointer(address, addressPtr);
    Pointer<Uint8> convertedMessage = _convertStringToUint8Pointer(message);
    Pointer<UnsignedInt> error = calloc<UnsignedInt>();
    int friendNumber = bindings.tox_friend_add(tox, addressPtr, convertedMessage, message.length, error);
    int err = error.value;
    log.info("sendFriendRequest - err: $err, friendNumber: $friendNumber");
    calloc.free(addressPtr);
    calloc.free(convertedMessage);
    calloc.free(error);
    return friendNumber;
  }

  Pointer<Uint8> _convertStringToUint8Pointer(String str) {
    return str.toNativeUtf8().cast<Uint8>();
  }

  Pointer<Char> _convertStringToCharPointer(String str) {
    return str.toNativeUtf8().cast<Char>();
  }

  String _convertPointerToString(Pointer<Uint8> ptr) {
    return ptr.cast<Utf8>().toDartString();
  }

  String _convertCharPointerToString(Pointer<Char> ptr) {
    return ptr.cast<Utf8>().toDartString();
  }

  Pointer<Uint8> _convertHexStringToPointer(String str, Pointer<Uint8> resultPtr) {
    Uint8List bytes = Uint8List.fromList(hex.decode(str));

    final nativeBytes = resultPtr.asTypedList(bytes.length);
    nativeBytes.setAll(0, bytes);

    return resultPtr;
  }
}

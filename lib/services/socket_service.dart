import 'dart:io';
import 'dart:convert';
import 'dart:async';

class SocketService {
 static const String HOST = '66.33.22.228';
static const int PORT = 42430;

  Future<Map<String, dynamic>> enviar(Map<String, dynamic> peticion) async {
    Socket socket = await Socket.connect(HOST, PORT,
        timeout: const Duration(seconds: 10));

    final completer = Completer<Map<String, dynamic>>();
    final buffer = StringBuffer();

    socket.listen(
      (datos) {
        buffer.write(utf8.decode(datos));
        try {
          final respuesta = jsonDecode(buffer.toString());
          if (!completer.isCompleted) {
            completer.complete(respuesta as Map<String, dynamic>);
          }
        } catch (_) {}
      },
      onDone: () {
        if (!completer.isCompleted) {
          try {
            final respuesta = jsonDecode(buffer.toString());
            completer.complete(respuesta as Map<String, dynamic>);
          } catch (e) {
            completer.completeError('Respuesta incompleta');
          }
        }
        socket.destroy();
      },
      onError: (e) {
        if (!completer.isCompleted) completer.completeError(e);
        socket.destroy();
      },
    );

    socket.write(jsonEncode(peticion));
    await socket.flush();

    return completer.future.timeout(const Duration(seconds: 30));
  }

  Future<Map<String, dynamic>> registrar({
    required String nombre,
    required String email,
    required String password,
    String telefono = '',
  }) =>
      enviar({'action': 'REGISTER', 'nombre': nombre, 'email': email, 'password': password, 'telefono': telefono});

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) =>
      enviar({'action': 'LOGIN', 'email': email, 'password': password});

  Future<Map<String, dynamic>> obtenerCatalogo() =>
      enviar({'action': 'GET_CATALOG'});

  Future<Map<String, dynamic>> realizarCompra({
    required String email,
    required String nombre,
    required List<Map<String, dynamic>> carrito,
  }) =>
      enviar({'action': 'PURCHASE', 'email': email, 'nombre': nombre, 'carrito': carrito});
}
// =============================================================
//  app_provider.dart  -  Estado global con Provider
// =============================================================

import 'package:flutter/foundation.dart';
import '../services/socket_service.dart';

class Producto {
  final int id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;
  final String categoria;

  Producto({required this.id, required this.nombre, required this.descripcion, required this.precio, required this.stock, required this.categoria});

  factory Producto.fromJson(Map<String, dynamic> j) => Producto(
        id: j['id'],
        nombre: j['nombre'],
        descripcion: j['descripcion'] ?? '',
        precio: (j['precio'] as num).toDouble(),
        stock: j['stock'],
        categoria: j['categoria'] ?? '',
      );
}

class ItemCarrito {
  final Producto producto;
  int cantidad;
  ItemCarrito({required this.producto, this.cantidad = 1});
  double get subtotal => producto.precio * cantidad;
}

class AppProvider extends ChangeNotifier {
  final SocketService _socket = SocketService();

  Map<String, dynamic>? _cliente;
  Map<String, dynamic>? get cliente => _cliente;
  bool get autenticado => _cliente != null;

  List<Producto> _productos = [];
  List<Producto> get productos => _productos;

  bool _cargandoCatalogo = false;
  bool get cargandoCatalogo => _cargandoCatalogo;

  final Map<int, ItemCarrito> _carrito = {};
  List<ItemCarrito> get carrito => _carrito.values.toList();

  int get cantidadItemsCarrito => _carrito.values.fold(0, (sum, i) => sum + i.cantidad);
  double get subtotalCarrito => _carrito.values.fold(0.0, (sum, i) => sum + i.subtotal);
  double get impuestoCarrito => subtotalCarrito * 0.12;
  double get totalCarrito => subtotalCarrito + impuestoCarrito;

  Map<String, dynamic>? _ultimaOrden;
  Map<String, dynamic>? get ultimaOrden => _ultimaOrden;

  String _error = '';
  String get error => _error;

  Future<bool> login(String email, String password) async {
    try {
      final resp = await _socket.login(email: email, password: password);
      if (resp['status'] == 'OK') {
        _cliente = resp['cliente'];
        _error = '';
        notifyListeners();
        return true;
      }
      _error = resp['mensaje'] ?? 'Error desconocido';
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> registrar(String nombre, String email, String password, String telefono) async {
    try {
      final resp = await _socket.registrar(nombre: nombre, email: email, password: password, telefono: telefono);
      if (resp['status'] == 'OK') {
        _error = '';
        return true;
      }
      _error = resp['mensaje'] ?? 'Error al registrar';
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void cerrarSesion() {
    _cliente = null;
    _carrito.clear();
    _ultimaOrden = null;
    notifyListeners();
  }

  Future<void> cargarCatalogo() async {
    _cargandoCatalogo = true;
    notifyListeners();
    try {
      final resp = await _socket.obtenerCatalogo();
      if (resp['status'] == 'OK') {
        _productos = (resp['productos'] as List).map((p) => Producto.fromJson(p)).toList();
        _error = '';
      } else {
        _error = resp['mensaje'] ?? 'Error al cargar catalogo';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _cargandoCatalogo = false;
      notifyListeners();
    }
  }

  void agregarAlCarrito(Producto prod) {
    if (_carrito.containsKey(prod.id)) {
      if (_carrito[prod.id]!.cantidad < prod.stock) _carrito[prod.id]!.cantidad++;
    } else {
      _carrito[prod.id] = ItemCarrito(producto: prod);
    }
    notifyListeners();
  }

  void quitarDelCarrito(int productoId) {
    if (_carrito.containsKey(productoId)) {
      if (_carrito[productoId]!.cantidad > 1) {
        _carrito[productoId]!.cantidad--;
      } else {
        _carrito.remove(productoId);
      }
    }
    notifyListeners();
  }

  void eliminarItemCarrito(int productoId) {
    _carrito.remove(productoId);
    notifyListeners();
  }

  void limpiarCarrito() {
    _carrito.clear();
    notifyListeners();
  }

  int cantidadEnCarrito(int productoId) => _carrito[productoId]?.cantidad ?? 0;

  Future<Map<String, dynamic>> realizarCompra() async {
    if (_carrito.isEmpty) return {'status': 'ERROR', 'mensaje': 'El carrito esta vacio'};
    if (_cliente == null) return {'status': 'ERROR', 'mensaje': 'Debe iniciar sesion'};

    final carritoJson = _carrito.values.map((i) => {'producto_id': i.producto.id, 'cantidad': i.cantidad}).toList();

    try {
      final resp = await _socket.realizarCompra(
        email: _cliente!['email'],
        nombre: _cliente!['nombre'],
        carrito: carritoJson,
      );
      if (resp['status'] == 'OK') {
        _ultimaOrden = resp;
        limpiarCarrito();
        notifyListeners();
      }
      return resp;
    } catch (e) {
      return {'status': 'ERROR', 'mensaje': e.toString()};
    }
  }
}
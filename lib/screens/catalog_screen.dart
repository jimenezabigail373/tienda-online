// =============================================================
//  catalog_screen.dart  -  Catalogo de productos
// =============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import 'cart_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _busqueda = '';
  String _categoriaFiltro = 'Todos';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AppProvider>().cargarCatalogo());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    final categorias = ['Todos', ...{...prov.productos.map((p) => p.categoria)}];

    final filtrados = prov.productos.where((p) {
      final coincideBusqueda =
          p.nombre.toLowerCase().contains(_busqueda.toLowerCase()) ||
          p.descripcion.toLowerCase().contains(_busqueda.toLowerCase());
      final coincideCategoria =
          _categoriaFiltro == 'Todos' || p.categoria == _categoriaFiltro;
      return coincideBusqueda && coincideCategoria;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogo'),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CartScreen())),
              ),
              if (prov.cantidadItemsCarrito > 0)
                Positioned(
                  top: 6, right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text('${prov.cantidadItemsCarrito}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.person_outline),
            onSelected: (v) { if (v == 'salir') prov.cerrarSesion(); },
            itemBuilder: (_) => [
              PopupMenuItem(enabled: false,
                  child: Text(prov.cliente?['nombre'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black))),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'salir', child: Text('Cerrar sesion')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar producto...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: categorias.length,
              itemBuilder: (_, i) {
                final cat = categorias[i];
                final sel = cat == _categoriaFiltro;
                return GestureDetector(
                  onTap: () => setState(() => _categoriaFiltro = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF1E5A96) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? const Color(0xFF1E5A96) : Colors.grey.shade300),
                    ),
                    child: Text(cat,
                        style: TextStyle(
                            color: sel ? Colors.white : Colors.grey.shade700,
                            fontSize: 12, fontWeight: FontWeight.w500)),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: prov.cargandoCatalogo
                ? const Center(child: CircularProgressIndicator())
                : filtrados.isEmpty
                    ? const Center(child: Text('Sin productos'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.62,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: filtrados.length,
                        itemBuilder: (_, i) => _tarjetaProducto(filtrados[i], prov),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaProducto(Producto prod, AppProvider prov) {
    final enCarrito = prov.cantidadEnCarrito(prod.id);
    final info = _infoCategoria(prod.categoria);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen con gradiente
          Container(
            height: 110,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [info['color1'] as Color, info['color2'] as Color],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    info['emoji'] as String,
                    style: const TextStyle(fontSize: 52),
                  ),
                ),
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(prod.categoria,
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: info['color1'] as Color)),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(prod.nombre,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(prod.descripcion,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  Text('\$ ${prod.precio.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Color(0xFF1E5A96),
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  Row(
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 11, color: prod.stock < 5 ? Colors.orange : Colors.grey.shade400),
                      const SizedBox(width: 3),
                      Text('Stock: ${prod.stock}',
                          style: TextStyle(
                              color: prod.stock < 5 ? Colors.orange : Colors.grey.shade500,
                              fontSize: 10)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Boton agregar / contador MAS GRANDE
                  enCarrito == 0
                      ? SizedBox(
                          width: double.infinity,
                          height: 38,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () => prov.agregarAlCarrito(prod),
                            icon: const Icon(Icons.add_shopping_cart, size: 16),
                            label: const Text('Agregar', style: TextStyle(fontSize: 13)),
                          ),
                        )
                      : Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E5A96).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF1E5A96).withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () => prov.quitarDelCarrito(prod.id),
                                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                                  child: const SizedBox(
                                    height: 38,
                                    child: Icon(Icons.remove, size: 20, color: Color(0xFF1E5A96)),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text('$enCarrito',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Color(0xFF1E5A96))),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () => prov.agregarAlCarrito(prod),
                                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
                                  child: const SizedBox(
                                    height: 38,
                                    child: Icon(Icons.add, size: 20, color: Color(0xFF1E5A96)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _infoCategoria(String cat) {
    const mapa = {
      'Electronica':    {'emoji': '💻', 'color1': Color(0xFF1E5A96), 'color2': Color(0xFF2E86C1)},
      'Accesorios':     {'emoji': '🖱️', 'color1': Color(0xFF6C3483), 'color2': Color(0xFF9B59B6)},
      'Audio':          {'emoji': '🎧', 'color1': Color(0xFF1A5276), 'color2': Color(0xFF2980B9)},
      'Almacenamiento': {'emoji': '💾', 'color1': Color(0xFF1E8449), 'color2': Color(0xFF27AE60)},
      'Mobiliario':     {'emoji': '🪑', 'color1': Color(0xFF784212), 'color2': Color(0xFFCA6F1E)},
    };
    return mapa[cat] ?? {'emoji': '📦', 'color1': const Color(0xFF2C3E50), 'color2': const Color(0xFF4CA1AF)};
  }
}
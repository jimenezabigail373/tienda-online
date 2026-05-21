// =============================================================
//  cart_screen.dart  -  Carrito de compras y checkout
// =============================================================

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import '../services/app_provider.dart';
import 'proforma_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _procesando = false;

  Future<void> _confirmarCompra() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar compra'),
        content: const Text(
            'Se generara una proforma y se enviara a tu correo. Continuar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar')),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _procesando = true);

    final prov    = context.read<AppProvider>();
    final result  = await prov.realizarCompra();

    setState(() => _procesando = false);

    if (!mounted) return;

    if (result['status'] == 'OK') {
      // Guardar PDF si viene en la respuesta
      File? archivoPdf;
      if (result['pdf_base64'] != null) {
        try {
          final bytes = base64Decode(result['pdf_base64']);
          final dir   = await getTemporaryDirectory();
          archivoPdf  = File('${dir.path}/${result['numero_orden']}.pdf');
          await archivoPdf.writeAsBytes(bytes);
        } catch (e) {
          debugPrint('Error guardando PDF: $e');
        }
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ProformaScreen(
            orden:      result,
            archivoPdf: archivoPdf,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['mensaje'] ?? 'Error al procesar compra'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        actions: [
          if (prov.carrito.isNotEmpty)
            TextButton.icon(
              onPressed: () => prov.limpiarCarrito(),
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              label: const Text('Vaciar',
                  style: TextStyle(color: Colors.white)),
            ),
        ],
      ),

      body: prov.carrito.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 72, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text('El carrito esta vacio',
                      style:
                          TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            )
          : Column(
              children: [
                // ── Lista de items ──────────────────────────
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: prov.carrito.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final item = prov.carrito[i];
                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 8),
                        leading: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F0FE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.inventory_2_outlined,
                              color: Color(0xFF1E5A96)),
                        ),
                        title: Text(item.producto.nombre,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                        subtitle: Text(
                          '\$ ${item.producto.precio.toStringAsFixed(2)} × ${item.cantidad}',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 13),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '\$ ${item.subtotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E5A96),
                                  fontSize: 15),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.close,
                                  color: Colors.red, size: 20),
                              onPressed: () => prov
                                  .eliminarItemCarrito(item.producto.id),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // ── Resumen de totales ──────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: 12,
                          offset: const Offset(0, -4)),
                    ],
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      _fila('Subtotal',
                          '\$ ${prov.subtotalCarrito.toStringAsFixed(2)}'),
                      const SizedBox(height: 6),
                      _fila('IVA (12%)',
                          '\$ ${prov.impuestoCarrito.toStringAsFixed(2)}'),
                      const Divider(height: 16),
                      _fila(
                        'TOTAL',
                        '\$ ${prov.totalCarrito.toStringAsFixed(2)}',
                        negrita: true,
                        colorValor: const Color(0xFF1E5A96),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              _procesando ? null : _confirmarCompra,
                          icon: _procesando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.check_circle_outline),
                          label: Text(
                              _procesando ? 'Procesando...' : 'Realizar compra'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _fila(String etiqueta, String valor,
      {bool negrita = false, Color? colorValor}) {
    final estilo = TextStyle(
        fontWeight: negrita ? FontWeight.bold : FontWeight.normal,
        fontSize: negrita ? 17 : 14,
        color: colorValor);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(etiqueta,
            style: TextStyle(
                fontWeight:
                    negrita ? FontWeight.bold : FontWeight.normal,
                fontSize: negrita ? 17 : 14)),
        Text(valor, style: estilo),
      ],
    );
  }
}

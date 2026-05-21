// =============================================================
//  proforma_screen.dart  -  Pantalla de la proforma
// =============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'catalog_screen.dart';

class ProformaScreen extends StatelessWidget {
  final Map<String, dynamic> orden;
  final File? archivoPdf;

  const ProformaScreen({
    super.key,
    required this.orden,
    this.archivoPdf,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proforma'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const CatalogScreen()),
              (_) => false,
            ),
            icon: const Icon(Icons.store_outlined, color: Colors.white),
            label: const Text('Seguir comprando',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),

      body: Column(
        children: [
          // ── Banner de exito ───────────────────────────────
          Container(
            width: double.infinity,
            color: Colors.green.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Colors.green, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Compra exitosa!',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.green)),
                      Text(
                        'Orden: ${orden['numero_orden']}\n'
                        'Se envio la proforma a tu correo.',
                        style: TextStyle(
                            color: Colors.green.shade800, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Resumen rapido ────────────────────────────────
          Container(
            color: const Color(0xFFF0F5FF),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _dato('Items',
                    '${(orden['items'] as List).length}'),
                _dato('Subtotal',
                    '\$ ${orden['subtotal'].toStringAsFixed(2)}'),
                _dato('IVA',
                    '\$ ${orden['impuesto'].toStringAsFixed(2)}'),
                _dato('Total',
                    '\$ ${orden['total'].toStringAsFixed(2)}',
                    resaltado: true),
              ],
            ),
          ),

          // ── Vista del PDF ─────────────────────────────────
          Expanded(
            child: archivoPdf != null
                ? PDFView(
                    filePath: archivoPdf!.path,
                    enableSwipe: true,
                    pageSnap: true,
                    fitPolicy: FitPolicy.BOTH,
                  )
                : _vistaResumenTexto(),
          ),
        ],
      ),
    );
  }

  Widget _dato(String label, String valor, {bool resaltado = false}) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(
                color: Colors.grey.shade600, fontSize: 11)),
        const SizedBox(height: 2),
        Text(valor,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: resaltado ? 15 : 13,
                color: resaltado
                    ? const Color(0xFF1E5A96)
                    : Colors.black87)),
      ],
    );
  }

  Widget _vistaResumenTexto() {
    final items = orden['items'] as List;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Detalle de la orden',
            style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item['cantidad']}x ${item['nombre']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  Text(
                    '\$ ${(item['subtotal'] as num).toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E5A96)),
                  ),
                ],
              ),
            )),
        const Divider(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('TOTAL',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            Text(
              '\$ ${orden['total'].toStringAsFixed(2)}',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF1E5A96)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.mail_outline,
                  color: Color(0xFF1E5A96)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  orden['mensaje'] ?? '',
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF1E5A96)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

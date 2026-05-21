// =============================================================
//  login_screen.dart  -  Login y registro de clientes
// =============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _cargando = false;

  // Controladores Login
  final _emailLogin    = TextEditingController();
  final _passwordLogin = TextEditingController();

  // Controladores Registro
  final _nombreReg    = TextEditingController();
  final _emailReg     = TextEditingController();
  final _telefonoReg  = TextEditingController();
  final _passwordReg  = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _cargando = true);
    final prov = context.read<AppProvider>();
    final ok = await prov.login(
      _emailLogin.text.trim(),
      _passwordLogin.text,
    );
    if (!ok && mounted) {
      _mostrarError(prov.error);
    }
    setState(() => _cargando = false);
  }

  Future<void> _registrar() async {
    setState(() => _cargando = true);
    final prov = context.read<AppProvider>();
    final ok = await prov.registrar(
      _nombreReg.text.trim(),
      _emailReg.text.trim(),
      _passwordReg.text,
      _telefonoReg.text.trim(),
    );
    if (mounted) {
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cuenta creada. Inicia sesion.'),
            backgroundColor: Colors.green,
          ),
        );
        _tabs.animateTo(0);
      } else {
        _mostrarError(prov.error);
      }
    }
    setState(() => _cargando = false);
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Cabecera ─────────────────────────────────────
            Container(
              width: double.infinity,
              color: const Color(0xFF1E5A96),
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: const Column(
                children: [
                  Icon(Icons.store_rounded, size: 56, color: Colors.white),
                  SizedBox(height: 10),
                  Text('TIENDA ONLINE',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2)),
                  SizedBox(height: 4),
                  Text('Tu catalogo en un click',
                      style: TextStyle(color: Color(0xFFAAC8EF), fontSize: 13)),
                ],
              ),
            ),

            // ── Tabs ─────────────────────────────────────────
            TabBar(
              controller: _tabs,
              labelColor: const Color(0xFF1E5A96),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1E5A96),
              tabs: const [
                Tab(text: 'Iniciar sesion'),
                Tab(text: 'Registrarse'),
              ],
            ),

            // ── Contenido ─────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _buildFormLogin(),
                  _buildFormRegistro(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormLogin() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _campo('Correo electronico', _emailLogin,
              icono: Icons.email_outlined,
              tipo: TextInputType.emailAddress),
          const SizedBox(height: 16),
          _campo('Contrasena', _passwordLogin,
              icono: Icons.lock_outline, esPassword: true),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _cargando ? null : _login,
              child: _cargando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Ingresar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormRegistro() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _campo('Nombre completo', _nombreReg, icono: Icons.person_outline),
          const SizedBox(height: 14),
          _campo('Correo electronico', _emailReg,
              icono: Icons.email_outlined,
              tipo: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _campo('Telefono (opcional)', _telefonoReg,
              icono: Icons.phone_outlined,
              tipo: TextInputType.phone),
          const SizedBox(height: 14),
          _campo('Contrasena', _passwordReg,
              icono: Icons.lock_outline, esPassword: true),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _cargando ? null : _registrar,
              child: _cargando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Crear cuenta'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _campo(
    String label,
    TextEditingController ctrl, {
    IconData? icono,
    bool esPassword = false,
    TextInputType tipo = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: esPassword,
      keyboardType: tipo,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icono != null ? Icon(icono) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

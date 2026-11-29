import 'package:flutter/material.dart';
import '../cores.dart';
import '../services/app_state.dart';
import 'calendar_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();

  bool _modoEntrar = true;
  bool _ocultarSenha = true;
  String? _erro;

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;
    final app = AppState.instance;

    if (_modoEntrar) {
      if (!app.entrar(_emailCtrl.text, _senhaCtrl.text)) {
        setState(() => _erro = 'E-mail ou senha incorretos.');
        return;
      }
    } else {
      if (!app.cadastrar(_nomeCtrl.text, _emailCtrl.text, _senhaCtrl.text)) {
        setState(() => _erro = 'Este e-mail já está cadastrado.');
        return;
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CalendarScreen()),
    );
  }

  InputDecoration _decoracao(String rotulo, IconData icone, {Widget? sufixo}) {
    return InputDecoration(
      labelText: rotulo,
      prefixIcon: Icon(icone, color: Cores.ciano),
      suffixIcon: sufixo,
      filled: true,
      fillColor: Colors.white.withOpacity(0.07),
      labelStyle: const TextStyle(color: Colors.white70),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Cores.ciano, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Cores.amarelo),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Cores.amarelo, width: 2),
      ),
      errorStyle: const TextStyle(color: Cores.amarelo),
    );
  }

  Widget _circulo(double tamanho, Gradient gradiente) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: gradiente),
    );
  }

  Widget _aba(String texto, bool ativa, VoidCallback aoTocar) {
    return Expanded(
      child: GestureDetector(
        onTap: aoTocar,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: ativa ? Cores.gradiente : null,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: ativa ? Colors.white : Colors.white60,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Planetas decorativos ao fundo
          Positioned(top: -70, right: -50, child: _circulo(220, Cores.gradiente)),
          Positioned(
              bottom: -90, left: -60, child: _circulo(260, Cores.gradienteCiano)),
          Positioned(
            top: 180,
            left: -30,
            child: _circulo(
              70,
              const LinearGradient(colors: [Cores.amarelo, Cores.rosa]),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Icon(Icons.public, size: 64, color: Cores.amarelo),
                      const SizedBox(height: 8),
                      ShaderMask(
                        shaderCallback: (r) => const LinearGradient(
                          colors: [Cores.ciano, Cores.rosa, Cores.amarelo],
                        ).createShader(r),
                        child: const Text(
                          'ÓRBITA',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 8,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const Text(
                        'suas tarefas, dia após dia',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Cores.fundoClaro.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                              color: Cores.roxo.withOpacity(0.6), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                children: [
                                  _aba('Entrar', _modoEntrar, () {
                                    setState(() {
                                      _modoEntrar = true;
                                      _erro = null;
                                    });
                                  }),
                                  _aba('Cadastrar', !_modoEntrar, () {
                                    setState(() {
                                      _modoEntrar = false;
                                      _erro = null;
                                    });
                                  }),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (!_modoEntrar) ...[
                              TextFormField(
                                controller: _nomeCtrl,
                                decoration:
                                    _decoracao('Nome', Icons.person_outline),
                                validator: (v) =>
                                    (v == null || v.trim().length < 2)
                                        ? 'Informe seu nome'
                                        : null,
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration:
                                  _decoracao('E-mail', Icons.alternate_email),
                              validator: (v) {
                                final t = v?.trim() ?? '';
                                if (!t.contains('@') || !t.contains('.')) {
                                  return 'E-mail inválido';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _senhaCtrl,
                              obscureText: _ocultarSenha,
                              decoration: _decoracao(
                                'Senha',
                                Icons.lock_outline,
                                sufixo: IconButton(
                                  icon: Icon(
                                    _ocultarSenha
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.white54,
                                  ),
                                  onPressed: () => setState(
                                      () => _ocultarSenha = !_ocultarSenha),
                                ),
                              ),
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'Mínimo de 6 caracteres'
                                  : null,
                            ),
                            if (_erro != null) ...[
                              const SizedBox(height: 12),
                              Text(_erro!,
                                  style: const TextStyle(color: Cores.amarelo)),
                            ],
                            const SizedBox(height: 22),
                            GestureDetector(
                              onTap: _enviar,
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  gradient: Cores.gradiente,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Cores.rosa.withOpacity(0.5),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _modoEntrar
                                      ? 'DECOLAR 🚀'
                                      : 'CRIAR MINHA CONTA',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
                                    fontSize: 16,
                                  ),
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
            ),
          ),
        ],
      ),
    );
  }
}

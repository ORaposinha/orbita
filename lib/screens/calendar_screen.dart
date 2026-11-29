import 'package:flutter/material.dart';
import '../cores.dart';
import '../services/app_state.dart';
import 'auth_screen.dart';
import 'task_list_screen.dart';

const _meses = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
];
const _diasSemana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

bool _mesmoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _app = AppState.instance;
  late DateTime _mesAtual;
  late DateTime _selecionado;

  @override
  void initState() {
    super.initState();
    final hoje = DateTime.now();
    _mesAtual = DateTime(hoje.year, hoje.month, 1);
    _selecionado = DateTime(hoje.year, hoje.month, hoje.day);
  }

  void _mudarMes(int delta) {
    setState(() {
      _mesAtual = DateTime(_mesAtual.year, _mesAtual.month + delta, 1);
    });
  }

  void _abrirLista() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskListScreen(dia: _selecionado)),
    );
  }

  void _sair() {
    _app.sair();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  Widget _celulaDia(DateTime data) {
    final hoje = _mesmoDia(data, DateTime.now());
    final selecionado = _mesmoDia(data, _selecionado);
    final total = _app.totalDo(data);
    final pendentes = _app.pendentesDo(data);

    Color? corPonto;
    if (total > 0) corPonto = pendentes > 0 ? Cores.amarelo : Cores.verde;

    return GestureDetector(
      onTap: () => setState(() => _selecionado = data),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          gradient: selecionado ? Cores.gradiente : null,
          color: selecionado ? null : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: hoje && !selecionado
              ? Border.all(color: Cores.ciano, width: 2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${data.day}',
              style: TextStyle(
                fontWeight: selecionado || hoje ? FontWeight.w900 : FontWeight.w500,
                color: selecionado ? Colors.white : Colors.white70,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: corPonto ?? Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primeiro = DateTime(_mesAtual.year, _mesAtual.month, 1);
    final deslocamento = primeiro.weekday % 7; // domingo = 0
    final diasNoMes = DateTime(_mesAtual.year, _mesAtual.month + 1, 0).day;

    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) {
        final total = _app.totalDo(_selecionado);
        final pendentes = _app.pendentesDo(_selecionado);
        final d = _selecionado;
        final dataTexto =
            '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Olá,',
                                style: TextStyle(color: Colors.white60)),
                            Text(
                              _app.nomeAtual,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Cores.ciano,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _sair,
                        icon: const Icon(Icons.logout, color: Cores.rosa),
                        tooltip: 'Sair',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Cores.fundoClaro,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                          color: Cores.roxo.withOpacity(0.6), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => _mudarMes(-1),
                              icon: const Icon(Icons.chevron_left,
                                  color: Cores.amarelo),
                            ),
                            Text(
                              '${_meses[_mesAtual.month - 1].toUpperCase()} ${_mesAtual.year}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _mudarMes(1),
                              icon: const Icon(Icons.chevron_right,
                                  color: Cores.amarelo),
                            ),
                          ],
                        ),
                        Row(
                          children: _diasSemana
                              .map((s) => Expanded(
                                    child: Center(
                                      child: Text(s,
                                          style: const TextStyle(
                                              color: Cores.rosa,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 6),
                        GridView.count(
                          crossAxisCount: 7,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: List.generate(deslocamento + diasNoMes, (i) {
                            if (i < deslocamento) return const SizedBox();
                            final dia = i - deslocamento + 1;
                            return _celulaDia(
                                DateTime(_mesAtual.year, _mesAtual.month, dia));
                          }),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: Cores.gradienteCiano,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dia $dataTexto',
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 20)),
                        const SizedBox(height: 4),
                        Text(
                          total == 0
                              ? 'Nenhuma tarefa por aqui ainda.'
                              : '$pendentes pendente(s) de $total tarefa(s).',
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: _abrirLista,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Cores.amarelo,
                            foregroundColor: Cores.fundo,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                          ),
                          icon: const Icon(Icons.rocket_launch),
                          label: const Text('ABRIR TAREFAS',
                              style: TextStyle(fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

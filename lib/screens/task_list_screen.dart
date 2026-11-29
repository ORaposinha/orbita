import 'package:flutter/material.dart';
import '../cores.dart';
import '../models/tarefa.dart';
import '../services/app_state.dart';

class TaskListScreen extends StatelessWidget {
  final DateTime dia;
  const TaskListScreen({super.key, required this.dia});

  AppState get _app => AppState.instance;

  /// Diálogo para adicionar tarefa (showDialog).
  void _abrirDialogoAdicionar(BuildContext context) {
    final controlador = TextEditingController();
    String? erro;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialogo) {
            void salvar() {
              if (controlador.text.trim().isEmpty) {
                setStateDialogo(() => erro = 'Digite o nome da tarefa');
                return;
              }
              _app.adicionar(dia, controlador.text);
              Navigator.pop(ctx);
            }

            return AlertDialog(
              backgroundColor: Cores.fundoClaro,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
                side: const BorderSide(color: Cores.ciano, width: 2),
              ),
              title: const Text('Nova missão ✨',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              content: TextField(
                controller: controlador,
                autofocus: true,
                onSubmitted: (_) => salvar(),
                decoration: InputDecoration(
                  hintText: 'O que você vai fazer?',
                  errorText: erro,
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.07),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar',
                      style: TextStyle(color: Colors.white60)),
                ),
                ElevatedButton(
                  onPressed: salvar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Cores.rosa,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Adicionar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _titulo(String texto, Color cor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(
        texto,
        style: TextStyle(
          color: cor,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _cartao(Tarefa t) {
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _app.remover(dia, t),
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Cores.rosa,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline, size: 28),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Cores.fundoClaro,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: t.concluida
                ? Cores.verde.withOpacity(0.5)
                : Cores.roxo.withOpacity(0.7),
            width: 1.5,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          leading: GestureDetector(
            onTap: () => _app.alternar(t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.concluida ? Cores.verde : Colors.transparent,
                border: Border.all(
                  color: t.concluida ? Cores.verde : Cores.ciano,
                  width: 2.5,
                ),
              ),
              child: t.concluida
                  ? const Icon(Icons.check, size: 20, color: Cores.fundo)
                  : null,
            ),
          ),
          title: Text(
            t.titulo,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: t.concluida ? Colors.white38 : Colors.white,
              decoration: t.concluida ? TextDecoration.lineThrough : null,
              decorationColor: Cores.verde,
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.close, color: Colors.white38),
            onPressed: () => _app.remover(dia, t),
            tooltip: 'Remover',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dataTexto =
        '${dia.day.toString().padLeft(2, '0')}/${dia.month.toString().padLeft(2, '0')}/${dia.year}';

    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) {
        final todas = _app.tarefasDo(dia);
        final pendentes = todas.where((t) => !t.concluida).toList();
        final concluidas = todas.where((t) => t.concluida).toList();

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _abrirDialogoAdicionar(context),
            backgroundColor: Cores.amarelo,
            foregroundColor: Cores.fundo,
            icon: const Icon(Icons.add),
            label: const Text('NOVA TAREFA',
                style: TextStyle(fontWeight: FontWeight.w900)),
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                    8, MediaQuery.of(context).padding.top + 8, 20, 24),
                decoration: const BoxDecoration(
                  gradient: Cores.gradiente,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(36)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tarefas do dia'),
                          Text(
                            dataTexto,
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Text('${pendentes.length}',
                            style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: Cores.amarelo)),
                        const Text('pendentes',
                            style: TextStyle(fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: todas.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🪐', style: TextStyle(fontSize: 64)),
                            SizedBox(height: 8),
                            Text('Espaço vazio por aqui...',
                                style: TextStyle(color: Colors.white60)),
                          ],
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        children: [
                          if (pendentes.isNotEmpty) ...[
                            _titulo('PENDENTES', Cores.amarelo),
                            ...pendentes.map(_cartao),
                          ],
                          if (concluidas.isNotEmpty) ...[
                            _titulo('CONCLUÍDAS', Cores.verde),
                            ...concluidas.map(_cartao),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

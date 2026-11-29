import 'package:flutter/foundation.dart';
import '../models/tarefa.dart';

/// Guarda usuários e tarefas em memória (sem Firebase).
/// Usa ChangeNotifier para as telas se atualizarem sozinhas.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  // ---------- Autenticação ----------
  final Map<String, String> _senhas = {}; // email -> senha
  final Map<String, String> _nomes = {}; // email -> nome
  String? _emailAtual;

  String get nomeAtual => _nomes[_emailAtual] ?? 'Explorador';

  bool cadastrar(String nome, String email, String senha) {
    final chave = email.trim().toLowerCase();
    if (_senhas.containsKey(chave)) return false;
    _senhas[chave] = senha;
    _nomes[chave] = nome.trim();
    _emailAtual = chave;
    notifyListeners();
    return true;
  }

  bool entrar(String email, String senha) {
    final chave = email.trim().toLowerCase();
    if (_senhas[chave] != senha) return false;
    _emailAtual = chave;
    notifyListeners();
    return true;
  }

  void sair() {
    _emailAtual = null;
    notifyListeners();
  }

  // ---------- Tarefas ----------
  // chave: "email|ano-mes-dia"
  final Map<String, List<Tarefa>> _tarefas = {};

  String _chave(DateTime d) => '$_emailAtual|${d.year}-${d.month}-${d.day}';

  /// Pendentes primeiro, depois concluídas; cada grupo em ordem alfabética.
  List<Tarefa> tarefasDo(DateTime dia) {
    final lista = List<Tarefa>.from(_tarefas[_chave(dia)] ?? []);
    lista.sort((a, b) {
      if (a.concluida != b.concluida) return a.concluida ? 1 : -1;
      return a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase());
    });
    return lista;
  }

  int totalDo(DateTime dia) => (_tarefas[_chave(dia)] ?? []).length;

  int pendentesDo(DateTime dia) =>
      (_tarefas[_chave(dia)] ?? []).where((t) => !t.concluida).length;

  void adicionar(DateTime dia, String titulo) {
    final lista = _tarefas.putIfAbsent(_chave(dia), () => []);
    lista.add(Tarefa(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      titulo: titulo.trim(),
    ));
    notifyListeners();
  }

  void remover(DateTime dia, Tarefa tarefa) {
    _tarefas[_chave(dia)]?.removeWhere((t) => t.id == tarefa.id);
    notifyListeners();
  }

  void alternar(Tarefa tarefa) {
    tarefa.concluida = !tarefa.concluida;
    notifyListeners();
  }
}

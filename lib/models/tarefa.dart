/// Representa uma tarefa diária. Por padrão nasce como não concluída.
class Tarefa {
  final String id;
  String titulo;
  bool concluida;

  Tarefa({
    required this.id,
    required this.titulo,
    this.concluida = false,
  });
}

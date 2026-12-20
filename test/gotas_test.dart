import 'package:estudos/models/conteudo.dart';
import 'package:estudos/services/gotas.dart';
import 'package:estudos/services/progresso_service.dart';
import 'package:flutter_test/flutter_test.dart';

Tema _tema(String id, String bloco, int questoes) => Tema(
  id: id,
  numero: 1,
  titulo: 'Tema $id',
  bloco: bloco,
  peso: bloco == 'gerais' ? 1 : 2,
  aula: 'Aula',
  cards: const <CardResumo>[],
  gatilhos: const <Gatilho>[],
  questoes: List<Questao>.generate(
    questoes,
    (int indice) => Questao(
      id: '$id-$indice',
      enunciado: 'Enunciado $indice do tema $id',
      alternativas: const <String>['primeira', 'segunda'],
      correta: 1,
      explicacao: 'Porque sim, no tema $id',
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a gota da caminhada cabe em trinta minutos de fala', () {
    final Gota gota = Gotas.montar(
      janela: JanelaDeEstudo.caminhada,
      temas: <Tema>[
        _tema('um', 'especificas', 12),
        _tema('dois', 'gerais', 12),
      ],
      progresso: ProgressoService(),
    );
    expect(gota.faixas, isNotEmpty);
    expect(gota.duracaoEstimada.inMinutes, lessThanOrEqualTo(30));
    expect(gota.caracteres, lessThanOrEqualTo(30000));
  });

  test('nenhuma faixa passa do limite de uma chamada de síntese', () {
    final Gota gota = Gotas.montar(
      janela: JanelaDeEstudo.academia,
      temas: <Tema>[_tema('um', 'especificas', 12)],
      progresso: ProgressoService(),
    );
    for (final Faixa faixa in gota.faixas) {
      expect(faixa.texto.length, lessThanOrEqualTo(4000));
    }
  });

  test('o roteiro fala a resposta certa e não deixa marcação de negrito', () {
    final Gota gota = Gotas.montar(
      janela: JanelaDeEstudo.caminhada,
      temas: <Tema>[_tema('um', 'especificas', 3)],
      progresso: ProgressoService(),
    );
    final String roteiro = gota.faixas
        .map((Faixa faixa) => faixa.texto)
        .join('\n');
    expect(roteiro.contains('A resposta é: segunda'), isTrue);
    expect(roteiro.contains('**'), isFalse);
  });
}

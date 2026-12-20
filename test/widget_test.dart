import 'package:estudos/models/conteudo.dart';
import 'package:estudos/services/simulado.dart';
import 'package:flutter_test/flutter_test.dart';

Tema _temaFalso({
  required String id,
  required String bloco,
  required int quantidadeDeQuestoes,
}) {
  return Tema(
    id: id,
    numero: 1,
    titulo: id,
    bloco: bloco,
    peso: bloco == 'gerais' ? 1 : 2,
    aula: 'Aula de teste',
    cards: const <CardResumo>[],
    gatilhos: const <Gatilho>[],
    questoes: List<Questao>.generate(
      quantidadeDeQuestoes,
      (int indice) => Questao(
        id: '$id-$indice',
        enunciado: 'Enunciado $indice',
        alternativas: const <String>['a', 'b', 'c', 'd', 'e'],
        correta: 0,
        explicacao: 'Porque sim',
      ),
    ),
  );
}

void main() {
  test('modo prova monta 36 específicas e 24 gerais', () {
    final List<Tema> temas = <Tema>[
      _temaFalso(id: 'esp1', bloco: 'especificas', quantidadeDeQuestoes: 30),
      _temaFalso(id: 'esp2', bloco: 'especificas', quantidadeDeQuestoes: 30),
      _temaFalso(id: 'ger1', bloco: 'gerais', quantidadeDeQuestoes: 30),
    ];

    final List<ItemDeSimulado> itens = Simulado.modoProva(temas);

    expect(itens.length, 60);
    expect(itens.where((ItemDeSimulado item) => item.tema.ehGeral).length, 24);
    expect(itens.where((ItemDeSimulado item) => !item.tema.ehGeral).length, 36);
  });

  test('a nota pondera as específicas pelo dobro das gerais', () {
    final List<Tema> temas = <Tema>[
      _temaFalso(id: 'esp', bloco: 'especificas', quantidadeDeQuestoes: 36),
      _temaFalso(id: 'ger', bloco: 'gerais', quantidadeDeQuestoes: 24),
    ];
    final List<ItemDeSimulado> itens = Simulado.modoProva(temas);
    final List<int?> todasCertas = itens.map((ItemDeSimulado item) => item.questao.correta).toList();

    final Apuracao cheia = Simulado.apurar(itens, todasCertas);

    expect(cheia.pontosPossiveis, 96);
    expect(cheia.nota, 10);
    expect(cheia.aprovado, isTrue);
  });

  test('bater a média sem o piso das específicas reprova', () {
    final List<Tema> temas = <Tema>[
      _temaFalso(id: 'esp', bloco: 'especificas', quantidadeDeQuestoes: 36),
      _temaFalso(id: 'ger', bloco: 'gerais', quantidadeDeQuestoes: 24),
    ];
    final List<ItemDeSimulado> itens = Simulado.modoProva(temas);
    int especificasMarcadas = 0;
    final List<int?> marcadas = itens.map((ItemDeSimulado item) {
      if (item.tema.ehGeral) return item.questao.correta;
      especificasMarcadas++;
      return especificasMarcadas <= 17 ? item.questao.correta : 3;
    }).toList();

    final Apuracao apuracao = Simulado.apurar(itens, marcadas);

    expect(apuracao.geraisCertas, 24);
    expect(apuracao.especificasCertas, 17);
    expect(apuracao.bateuPisoEspecificas, isFalse);
    expect(apuracao.aprovado, isFalse);
    expect(apuracao.motivosDaReprovacao, contains('não bateu o piso das específicas'));
  });

  test('questão em branco entra como erro', () {
    final List<Tema> temas = <Tema>[
      _temaFalso(id: 'esp', bloco: 'especificas', quantidadeDeQuestoes: 2),
    ];
    final Tema tema = temas.first;
    final List<ItemDeSimulado> itens = Simulado.doTema(tema);

    final Apuracao apuracao = Simulado.apurar(itens, <int?>[null, itens[1].questao.correta]);

    expect(apuracao.erros.length, 1);
    expect(apuracao.erros.first.marcada, isNull);
  });
}

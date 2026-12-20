import 'package:estudos/models/caso.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('conta as linhas pelo tamanho da linha manuscrita', () {
    final String umaLinha = 'a' * 70;
    expect(RegraDoEstudoDeCaso.linhasDe(umaLinha), 1);
    expect(RegraDoEstudoDeCaso.linhasDe('$umaLinha${'b' * 5}'), 2);
    expect(RegraDoEstudoDeCaso.linhasDe('   '), 0);
  });

  test('cada parágrafo começa em linha nova, como na folha da prova', () {
    final String doisParagrafos = '${'a' * 10}\n${'b' * 10}';
    expect(RegraDoEstudoDeCaso.linhasDe(doisParagrafos), 2);
  });

  test('separa as perguntas do comando pelas letras', () {
    const Caso caso = Caso(
      id: 'teste',
      titulo: 'Caso de teste',
      comando:
          'Narrativa do caso. a) primeira pergunta; b) segunda pergunta; c) terceira pergunta.',
      linhasMaximas: 30,
      espelho: <ItemDeEspelho>[],
      temas: <String>[],
      observacao: '',
    );
    expect(caso.perguntasDoComando.length, 3);
    expect(caso.perguntasDoComando.first.startsWith('a)'), isTrue);
  });

  test('a nota mínima da discursiva é cinco', () {
    const CorrecaoDoCaso abaixo = CorrecaoDoCaso(
      casoId: 'teste',
      nota: 4.9,
      criterios: <CriterioAvaliado>[],
      espelho: <ItemDeEspelhoAvaliado>[],
      receita: <ParteDaReceita>[],
      ajustes: <AjusteDeTexto>[],
      linhasEstimadas: 28,
      veredito: '',
    );
    expect(abaixo.habilitado, isFalse);
  });
}

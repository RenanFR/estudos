# Serviço de correção e de áudio

A correção do estudo de caso usa a API da Anthropic e as gotas de áudio usam a API de síntese de voz da OpenAI. As duas chaves já existem no Parameter Store da conta `agamatec`. Elas não podem ir no app: o site é público e qualquer pessoa leria a chave no bundle.

Por isso existe esta função. Ela fica na AWS, lê as chaves do Parameter Store, e só responde a quem mandar a senha certa no cabeçalho `x-senha`. O app guarda o endereço e a senha no próprio aparelho.

## Publicar

```bash
./servico/publicar.sh
```

O script cria o que faltar e não mexe no que já existe:

- o parâmetro `/config/estudos/senha`, com uma senha sorteada na hora, só se ele ainda não existir
- o papel `estudos-correcao-papel`, com permissão de ler os três caminhos de parâmetro e nada mais
- a função `estudos-correcao`, com Function URL e CORS liberado para `renanfr.github.io`

No fim ele imprime o endereço e, na primeira vez, a senha. Os dois vão na tela "Correção e áudio" do app, que fica no rodapé da tela inicial.

## As duas rotas

`POST /corrigir` recebe o caso, o espelho e o texto, e devolve a nota de 0 a 10 com os quatro critérios, o espelho item a item, o encaixe do texto na receita e os trechos para reescrever.

`POST /gota` recebe um trecho de roteiro de até 4.000 caracteres e devolve um mp3. O app quebra a gota em faixas de cerca de três minutos e pede uma por vez, porque a resposta de uma função tem teto de 6 MB.

## O que custa

A correção de uma redação de 30 linhas fica na casa de centavos de dólar. Uma gota de 30 minutos são cerca de 30 mil caracteres de síntese, algo perto de US$ 0,45; a de uma hora, o dobro. O app mostra a estimativa antes de gerar e guarda as faixas enquanto a tela estiver aberta.

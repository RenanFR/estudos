# Guia para escrever o roteiro visual de uma aula

Este guia é o contrato entre quem escreve o descritor de cenas e o motor
`ferramentas/cenas.py`. Leia inteiro antes de escrever a primeira cena.

## O problema que este formato resolve

As aulas em vídeo eram slides preguiçosos: repetiam por escrito o que a voz
dizia e ficavam minutos parados na tela enquanto a narração já tinha mudado de
assunto três vezes. A regra agora é outra. A imagem é um esquema que ancora o
raciocínio, ela muda quando o assunto muda, e o que fixa de verdade é a âncora
caricata: o desenho exagerado, a piada visual, o formato de meme que a pessoa
lembra na hora da prova.

## Como o motor funciona

O áudio da aula já existe e não vai ser regravado. O roteiro falado também já
existe, em texto. O motor transcreve o áudio, alinha palavra por palavra contra
o roteiro e descobre em que segundo cada frase é falada.

Você não informa tempo nenhum. Você informa **marcas**: trechos copiados
literalmente do roteiro. Cada marca vira o instante em que aquele desenho entra.

- A `marca` da cena é a frase em que a narração começa aquele assunto.
- A `marca` de cada elemento é a frase em que a narração chega naquele item.
- Cada elemento acende no seu segundo e empurra o anterior para segundo plano.
- Entre um estado e outro o motor anima a entrada: o elemento sobe, aparece e,
  quando é desenho, o traço se desenha na tela. Isso é automático.

### Regras das marcas, todas obrigatórias

1. A marca é texto **copiado e colado do roteiro**, com acento e pontuação
   iguais. Não reescreva, não corrija, não resuma.
2. A marca precisa aparecer **exatamente uma vez** no arquivo do roteiro. Se o
   trecho se repete, estenda a frase até ficar único.
3. As marcas precisam estar em **ordem crescente** de posição no roteiro, tanto
   entre cenas quanto entre elementos da mesma cena.
4. Marca curta demais colide com o resto do texto. Use de 4 a 12 palavras.
5. Nunca use a mesma marca duas vezes no descritor.

## Ritmo, que é o ponto da reclamação

- A imagem nunca pode ficar **mais de 25 segundos** parada. O validador reprova.
- O alvo é uma troca a cada **8 a 14 segundos**.
- Uma aula de 30 minutos precisa de algo entre 25 e 40 cenas e de 130 a 220
  trocas de imagem no total.
- Cena longa demais é sinal de que faltou dividir: quebre em duas cenas com
  títulos diferentes, ou acrescente elementos onde a narração enumera coisas.

## Estrutura do descritor

Arquivo `ferramentas/aulas/<nome>.cenas.json`:

```json
{
  "nome": "aula04-lgpd",
  "cabecalho": "Aula 05, LGPD no setor público",
  "roteiro": "/caminho/absoluto/AulaXX_roteiro.txt",
  "audio": "/caminho/absoluto/AulaXX.mp3",
  "saida": "/caminho/absoluto/AulaXX_Tema.mp4",
  "cenas": [ ... ]
}
```

Copie `cabecalho`, `roteiro`, `audio` e `saida` do descritor antigo da mesma
aula (`ferramentas/aulas/<nome>.json`), sem mudar nada. O `nome` é o nome do
arquivo sem a extensão.

A primeira cena é sempre a capa.

## Vocabulário de cenas

Todos os elementos aceitam `titulo` e `marca`. O `texto` é opcional e alguns
layouts não o exibem. `**negrito**` destaca em roxo e `__assim__` destaca em
âmbar, nos títulos e nos textos.

Os limites de caracteres abaixo não são sugestão: acima deles o texto estoura o
quadro e o validador reprova.

### Esquemas (o esqueleto do raciocínio)

| tipo | para que serve | elementos | título | texto |
|---|---|---|---|---|
| `capa` | abertura, só `titulo` e `nota` | 0 | | |
| `piramide` | hierarquia, instância, escalonamento | 3 a 5 | 30 | 60 |
| `cartoes` | itens paralelos, com `"colunas": 2, 3 ou 4` | 2 a 8 | 58 | 86 |

**Cartões cabem em duas linhas e só.** A partir da terceira, o motor desenha
fora do quadro e a linha some no vídeo sem deixar rastro. Faça a conta antes:
`arredonda_para_cima(caixas / colunas)` tem que dar no máximo 2. Seis caixas em
2 colunas somem pela metade; as mesmas seis em 3 colunas cabem, e sete pedem 4.
Refaça essa conta toda vez que acrescentar caixa a um cartão que já existe, que
é de onde o defeito nasce. O validador reprova isso desde agora.

| `fluxo` | etapas em sequência, com seta desenhada | 2 a 4 | 34 | 54 |
| `lista` | enumeração numerada, usa `rotulo` como número | 3 a 7 | 70 | 100 |
| `contraste` | dois lados opostos | 2 | 60 | 110 |
| `chips` | vocabulário, rol de conceitos acendendo um a um | 4 a 24 | 32 | não exibe |
| `destaque` | uma frase que ocupa a tela inteira | 1 a 2 | 52 | 70 |
| `tempo` | linha do tempo, `rotulo` é a data, com trilho que avança | 3 a 6 | 34 | não exibe |
| `organograma` | quem manda em quem, primeiro elemento é o topo | 3 a 5 | 48 | 70 |
| `camadas` | níveis empilhados, da base ao topo | 3 a 6 | 60 | 100 |

### Âncoras caricatas (o que fixa)

Toda aula precisa de **no mínimo cinco** cenas desta família e de **pelo menos
um `meme`**. O validador reprova sem isso.

**`vinheta`** — de duas a quatro figuras desenhadas lado a lado, cada uma com
nome, uma linha e a `marca`. Fecha com `legenda`, a frase caricata que amarra
tudo. É o cavalo de batalha: use para dar cara aos atores de uma norma, aos
papéis de um processo, aos tipos de incidente.

```json
{
  "tipo": "vinheta",
  "marca": "trecho literal do roteiro",
  "rotulo": "Quem é quem",
  "titulo": "Os três que aparecem em toda prova",
  "legenda": "Nenhum deles se fala, e todos assinam o mesmo papel",
  "elementos": [
    {"desenho": "chefe", "titulo": "Controlador", "texto": "decide o que fazer com o dado", "marca": "..."},
    {"desenho": "robo", "titulo": "Operador", "texto": "executa sem perguntar", "marca": "..."}
  ]
}
```
Título até 40, texto até 70.

**`meme`** — estrutura cômica desenhada. Escolha o `formato`:

- `recusa_aceita`: painéis em que cada item é recusado ou aprovado. Cada
  elemento leva `"reacao": "recusa"` ou `"reacao": "aceita"`. De 2 a 4.
  Serve para "o que o candidato acha" contra "o que a norma diz".
- `cerebro`: de 3 a 5 painéis em escalada, o desenho cresce e brilha a cada
  degrau. Serve para níveis de maturidade, de ingenuidade a domínio.
- `tudo_bem`: a figura sentada tranquila no meio do incêndio. De 3 a 6
  elementos; os problemas são elementos comuns e o fecho leva
  `"remate": true`. Serve para risco aceito, dívida técnica, prazo estourado.
- `dois_botoes`: dois caminhos e a escolha que faz suar. Dois elementos com
  `desenho` próprio e um terceiro opcional com o remate. Serve para dilema,
  trade-off, decisão de banca.

Título até 56, texto até 110.

**`fala`** — o narrador caricato soltando a ironia num balão grande. De 1 a 3
falas, cada uma com `marca`. A cena aceita `desenho` para escolher a figura.
Use nos momentos de deboche do roteiro. Título até 95.

**`placa`** — placa de atenção com as pegadinhas de prova. De 2 a 4 avisos. O layout encolhe sozinho conforme a quantidade.
Use para "a banca troca X por Y", "o prazo não é 30, é 15". Título até 60,
texto até 100.

**`rotulado`** — um desenho grande no centro com etiquetas em volta apontando
as partes. A cena exige `desenho`. De 2 a 4 etiquetas, título até 44, texto
até 70. Use para anatomia de um artefato: as partes de um PDTI, o que tem
dentro de um plano de contratação.

## Os desenhos

Os nomes válidos saem de `pictogramas.py`. Liste com:

```bash
cd /Users/renanrodrigues/Projects/estudos_app/ferramentas && python3 -c "import pictogramas; print(', '.join(pictogramas.nomes()))"
```

Nome inexistente derruba o render. Escolha pelo sentido, não pelo objeto
literal: para uma norma que ninguém cumpre, `elefante` diz mais que
`documento`.

## Tom do texto

O app inteiro usa sarcasmo, ironia e analogia a serviço da memória. O roteiro
falado já tem esse tom: aproveite as piadas que já estão lá, não invente outras
por cima.

- Nunca travessão, nunca emoji, nunca "·" como separador.
- Vírgula no lugar de ponto médio.
- Texto de apoio soa falado, não slogan. Sem antítese arrumadinha e sem remate
  rimado.
- O título da cena é o conceito, não a piada. A piada vai na `legenda`, no
  `remate` ou na `fala`.

## Como validar e renderizar

```bash
cd /Users/renanrodrigues/Projects/estudos_app
python3 ferramentas/validar_cenas.py ferramentas/aulas/<nome>.cenas.json
```

O validador confere tipos, limites, marcas únicas, ordem, pictogramas e o
ritmo medido contra o áudio. Só siga com ele aprovando.

Para ver como ficou antes de publicar, renderize e olhe quadros amostrados:

```bash
python3 ferramentas/cenas.py ferramentas/aulas/<nome>.cenas.json /private/tmp/claude-501/s/752776957142/scratchpad/video-<nome>
```

Para publicar no Firebase Storage e gravar no tema do app:

```bash
python3 ferramentas/publicar_aula.py ferramentas/aulas/<nome>.cenas.json tema:<id-do-tema> <nome>
```

## Quando o áudio não bate com o roteiro

Em uma aula o roteiro foi editado depois da gravação, então há trecho escrito
que a voz nunca diz. Nesses pontos o alinhamento erra e a imagem desencontra.
A saída é medir o segundo real e gravá-lo direto na cena ou no elemento, no
lugar da marca:

```json
{"tipo": "vinheta", "segundos": 1143, "titulo": "...", "elementos": [...]}
```

Use isso só onde o alinhamento falhou de fato, nunca como atalho para não
procurar a marca. Para descobrir o segundo real, leia a transcrição em
`ferramentas/tempos/<nome>.json`, que tem os segmentos com `start`, `end` e
`text` do que foi realmente falado.

## Duas coisas que custam tempo e surpreendem

O `publicar_aula.py` **renderiza o vídeo inteiro de novo** antes de enviar. Ele
não reaproveita o MP4 que você já renderizou para revisar. Conte com um render
a mais por aula e nunca dispare uma publicação enquanto outro render seu estiver
rodando.

A folha de contato acha texto cortado, título batendo no palco e cena ilegível.
Ela **não** acha quadro vazio, porque na escala reduzida uma tira de quatro
etiquetas parece tão ocupada quanto uma lista cheia. Para isso, abra o PNG em
tamanho real das cenas de `chips` com poucos itens e de `cartoes` com duas ou
três caixas.

## Imagem real no lugar do pictograma

A cena e o elemento aceitam a chave `imagem`, que vence o `desenho` quando as duas
existem. O valor é a chave de uma entrada em `ferramentas/imagens/catalogo.json`,
nunca uma URL solta. O arquivo é baixado uma vez para `ferramentas/imagens/arquivos/`
e o render lê do disco, então não depende de rede nem do site continuar no ar.

Para catalogar:

    python3 ferramentas/imagens.py adicionar <chave> <url> autor=... origem=... descricao=...
    python3 ferramentas/imagens.py conferir

O validador recusa `imagem` que não esteja no catálogo, então o erro aparece em
dois segundos e não depois de meia hora de render.

### Onde a imagem entra

Entra em `fala`, `placa`, `rotulado`, `vinheta` e no meme `tudo_bem`. Nesses cinco o
pictograma sempre foi decoração ao lado do texto, e a imagem ocupa o lugar dele num
quadro de 2 a 3 vezes o tamanho.

Não entra nos memes `cerebro`, `recusa_aceita` e `dois_botoes`. Esses três formatos
já são memes desenhados em SVG, com painéis e reações próprias, então imagem real
dentro deles vira meme dentro de meme. O validador recusa.

### O que torna uma imagem boa aqui

A imagem precisa mostrar a coisa de que a cena fala, não o clima da cena. Um foguete
em "DevOps, DevSecOps e testes de software" não ancora nada: ancoraria uma esteira
de deploy, um semáforo de pipeline ou a tela de um build quebrado. Antes de escolher,
responda em uma frase o que a imagem mostra e por que quem assiste lembraria dela
depois. Se a resposta couber em qualquer outra cena, a imagem está errada.

Pictograma repetido em assunto diferente é o defeito que motivou tudo isso:
`pessoa_cansada` apareceu 19 vezes em aulas sem relação entre si.

### Onde procurar

Meme: `https://i.imgflip.com/<id>.jpg`, que é a imagem limpa do modelo, sem legenda.
Foto: a API do Openverse devolve licença e autor junto do resultado, o que já
preenche os campos do catálogo.

    https://api.openverse.org/v1/images/?q=<busca>&license=cc0,pdm&page_size=5

Prefira a imagem sem legenda em inglês embutida: a legenda da aula é o texto da cena,
e meme legendado em inglês brigando com título em português lê mal.

# Estudos

App pessoal de estudo, em Flutter, com dois modos.

**Modo concurso**: resumo visual por tema, simulado por tema e modo prova no formato do edital (60 questões, 4h30, específicas com peso 2). Cada questão errada abre direto o ponto do material que responde por ela.

**Modo entrevista**: contexto da empresa, histórias prontas, perguntas prováveis com os pontos que não podem faltar, e treino em que você responde em voz alta antes de conferir.

O progresso fica no aparelho, em `shared_preferences`. Não há conta, servidor nem telemetria.

## Rodar

```bash
flutter pub get
flutter run -d chrome
```

## Publicar a versão web

```bash
flutter build web --release --base-href /estudos/
rm -rf docs && cp -r build/web docs && touch docs/.nojekyll
```

O GitHub Pages serve a pasta `docs/` do `main`.

## Conteúdo

O conteúdo vive em `assets/data`, em JSON, separado do código:

- `index.json` lista os concursos e os processos seletivos
- `temas/NN-nome.json` traz, por tema, a analogia, os cards de mecanismo, número e pegadinha, os gatilhos de enunciado e as questões
- `entrevistas/nome.json` traz contexto, abertura, histórias, perguntas e armadilhas

Cada questão aponta, no campo `card`, o card do resumo que a responde. É esse campo que faz o botão "Revisar o material deste ponto" cair no lugar certo.

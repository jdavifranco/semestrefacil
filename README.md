# SemestreFácil

Aplicativo Android para estudantes universitários acompanharem planos de ensino, provas e trabalhos em um só lugar.

## Como rodar

Requer Flutter 3.47 ou mais recente.

```
flutter pub get
flutter run
```

## Geração de código

| Depois de alterar | Rode |
| --- | --- |
| `lib/l10n/*.arb` | `make intl` ou `dart run intl_utils:generate` |
| tabelas do drift ou anotações do injectable | `make build-runner` ou `dart run build_runner build` |
| `assets/images/logo.png` (ícone do app) | `dart pub global activate flutter_launcher_icons` e `dart pub global run flutter_launcher_icons` |

Não edite à mão `lib/generated/` nem arquivos `*.g.dart` e `*.config.dart`.

## Arquitetura

```
presentation ──▶ domain ◀── data
```

```
lib/
  main.dart          inicialização
  app.dart           MaterialApp.router, tema e idiomas
  di/                get_it + injectable (configureDependencies e módulos)
  domain/            modelos, interfaces de repositório e casos de uso (Dart puro)
  data/              datasources, implementações dos repositórios e banco (drift)
  presentation/
    blocs/           estado global (MainBloc)
    constants/       AppImages
    navigation/      NavigationController (go_router) e a barra de abas
    screens/         uma pasta por tela
    theme/           cores, tipografia e temas claro e escuro
    widgets/         widgets usados por mais de uma tela
  l10n/              textos (pt é o principal, en é a tradução)
  generated/         classe S, gerada a partir dos .arb
```

`domain` não importa Flutter nem `data`, e `presentation` não importa `data`. Os blocs usam casos de uso, nunca repositórios ou datasources direto. O fluxo de `settings` (preferência de tema) passa pelas três camadas e serve de exemplo.

### Injeção de dependências

O `get_it` guarda as dependências e o `injectable` gera o registro a partir das anotações:

- `@injectable` em casos de uso e datasources.
- `@Injectable(as: Interface)` nas implementações de repositório.
- Dependências que precisam ser montadas à mão (banco, `SharedPreferences`) ficam em um `@module` em `lib/di/`.

Só os `*_entry.dart` e o `app.dart` chamam `getIt()`. As outras classes recebem tudo pelo construtor.

### Dados locais

Disciplinas e atividades ficam no banco local (drift), que começa vazio. O estudante cria as disciplinas na aba Disciplinas (em "Nova disciplina", importando o plano de ensino ou só com nome e cor) ou no formulário de atividade. Excluir uma disciplina exclui as atividades dela na mesma transação. Para recomeçar do zero, limpe os dados do aplicativo no Android.

Quem instalou uma versão anterior ainda tem o semestre fictício que ela criava. As disciplinas dele podem ser excluídas pela aba Disciplinas.

### Leitura dos planos de ensino

O PDF é escolhido pelo seletor do sistema (`file_picker`) e lido no próprio aparelho com o `pdfrx` (PDFium). Nada sai do celular. A leitura tem três partes, cada uma em sua camada:

1. `PdfTextDataSource` (data) remonta as linhas de cada página pela posição das palavras, porque o PDF costuma guardar as tabelas coluna por coluna. As células de uma linha da tabela ficam separadas por três espaços.
2. `SyllabusParser` (domain, Dart puro) acha a disciplina e as datas nessas linhas. Segue o modelo de plano de ensino da UFOP: a tabela de atividades avaliativas e o cronograma. Quando as duas discordam, vale o cronograma e a outra data aparece como aviso na revisão. Para aceitar outro formato de plano, só essa classe muda.
3. A tela de revisão (`SyllabusReviewEntry`) mostra o que foi achado. O estudante desmarca, corrige e só então salva, pelo caso de uso `SaveSyllabusActivities`, que reaproveita a disciplina de mesmo nome ou cria uma nova.

Os testes do parser usam linhas no formato dos planos reais de 2026/2, sem nomes nem e-mails de professores. PDFs digitalizados (só imagem) não têm texto: a tela avisa que as datas desses precisam ser cadastradas à mão.

#### Acertos nos planos reais

Medido em 09/12/2026 com o APK de release (1.1.0) no emulador. Cada plano foi importado até a tela de revisão, sem salvar, e o resultado foi comparado com as avaliações datadas do PDF (tabela de atividades avaliativas e cronograma). Os PDFs não estão no repositório.

| Plano | Avaliações com data no PDF | Achadas na data certa | A mais | Observação |
| --- | --- | --- | --- | --- |
| CSI485 Engenharia de Software I | 13 | 13 | 0 | Correções de prova e feriados ficaram de fora, como devem. |
| CSI990 Projeto Integrador I | 5 | 5 | 1 | A mais: aula "Seminário" do cronograma. "Relatório final e apresentação" (04/12) veio com o nome do cronograma, "Apresentação de trabalhos". |
| CSI012 Análise Numérica | 7 | 7 | 0 | Avisou que a Prova 3 é 11/12 no cronograma e 18/12 na tabela. |
| ELT551 Modelagem e Análise de Sistemas Lineares | 4 | 4 | 0 | Avisou que a Prova 1 é 02/10 no cronograma e 12/10 na tabela. |
| CEA076 Introdução a Libras | 7 | 0 | 0 | As duas tabelas são imagens. A tela mostra "Nenhuma data encontrada". |

Nos quatro planos com texto, foram 29 de 29. Contando o de Libras, 29 de 36. Avaliações sem data no plano ("Várias", "Ao longo do semestre", "N/A") não entram na conta.

### Plano de ensino de exemplo

`exemplos/plano-de-ensino-exemplo.pdf` é um plano fictício (Programação Funcional, 2027/1) para testar a importação sem usar um plano real. O app acha nele 6 datas, uma delas só no cronograma, e mostra o aviso de data divergente na Prova 2. Para colocá-lo no emulador:

```
adb push exemplos/plano-de-ensino-exemplo.pdf /sdcard/Download/
```

O PDF é gerado por `exemplos/gerar_plano_exemplo.py`, que só usa a biblioteca padrão do Python. Para mudar as datas, edite o script, rode `python exemplos/gerar_plano_exemplo.py` e atualize as mesmas linhas no grupo `the sample syllabus` de `test/domain/syllabus/syllabus_parser_test.dart`.

### Nova tabela

Crie o arquivo em `lib/data/database/tables/`, registre a tabela em `AppDatabase`, aumente `schemaVersion`, adicione um bloco `if (from < N)` em `onUpgrade` e rode `make build-runner`. Só os datasources consultam o banco.

### Nova tela

Crie `lib/presentation/screens/<tela>/` com:

- `<tela>_entry.dart`: declara `static const path` e fornece o bloc, com as dependências vindas do `getIt()`: `TelaBloc(getIt(), getIt())..init()`.
- `<tela>_bloc.dart`: `Cubit` com `init()` e os métodos da tela.
- `<tela>_state.dart`: estado imutável com `copyWith`.
- `<tela>_effect.dart`: ações únicas, como snackbar e navegação. Só se a tela precisar.
- `<tela>_screen.dart`: a interface.

Depois registre a rota em `NavigationController`, sempre apontando para o `Entry`. As abas da barra inferior (Atividades, Calendário e Disciplinas) são os ramos do `StatefulShellRoute`. As outras telas são rotas de primeiro nível e abrem por cima da barra. Navegue com `context.push(OutraEntry.path)` (o voltar retorna à tela atual) ou `context.go(OutraEntry.path)` (troca de aba e fecha o que estava aberto por cima).

### Textos, cores e imagens

- Textos: `S.of(context).chave`
- Cores e tipografia: `context.colors` e `context.typography`
- Imagens: `AppImages.nome`

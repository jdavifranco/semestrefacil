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
    navigation/      NavigationController (go_router)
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

Disciplinas e atividades ficam no banco local (drift), que começa vazio. O estudante cria as disciplinas na tela Disciplinas, no formulário de atividade ou ao salvar um plano de ensino. Excluir uma disciplina exclui as atividades dela na mesma transação. Para recomeçar do zero, limpe os dados do aplicativo no Android.

Quem instalou uma versão anterior ainda tem o semestre fictício que ela criava. As disciplinas dele podem ser excluídas pela tela Disciplinas.

### Leitura dos planos de ensino

O PDF é escolhido pelo seletor do sistema (`file_picker`) e lido no próprio aparelho com o `pdfrx` (PDFium). Nada sai do celular. A leitura tem três partes, cada uma em sua camada:

1. `PdfTextDataSource` (data) remonta as linhas de cada página pela posição das palavras, porque o PDF costuma guardar as tabelas coluna por coluna. As células de uma linha da tabela ficam separadas por três espaços.
2. `SyllabusParser` (domain, Dart puro) acha a disciplina e as datas nessas linhas. Segue o modelo de plano de ensino da UFOP: a tabela de atividades avaliativas e o cronograma. Quando as duas discordam, vale o cronograma e a outra data aparece como aviso na revisão. Para aceitar outro formato de plano, só essa classe muda.
3. A tela de revisão (`SyllabusReviewEntry`) mostra o que foi achado. O estudante desmarca, corrige e só então salva, pelo caso de uso `SaveSyllabusActivities`, que reaproveita a disciplina de mesmo nome ou cria uma nova.

Os testes do parser usam linhas no formato dos planos reais de 2026/2, sem nomes nem e-mails de professores. PDFs digitalizados (só imagem) não têm texto: a tela avisa que as datas desses precisam ser cadastradas à mão.

### Nova tabela

Crie o arquivo em `lib/data/database/tables/`, registre a tabela em `AppDatabase`, aumente `schemaVersion`, adicione um bloco `if (from < N)` em `onUpgrade` e rode `make build-runner`. Só os datasources consultam o banco.

### Nova tela

Crie `lib/presentation/screens/<tela>/` com:

- `<tela>_entry.dart`: declara `static const path` e fornece o bloc, com as dependências vindas do `getIt()`: `TelaBloc(getIt(), getIt())..init()`.
- `<tela>_bloc.dart`: `Cubit` com `init()` e os métodos da tela.
- `<tela>_state.dart`: estado imutável com `copyWith`.
- `<tela>_effect.dart`: ações únicas, como snackbar e navegação. Só se a tela precisar.
- `<tela>_screen.dart`: a interface.

Depois registre a rota em `NavigationController`, sempre apontando para o `Entry`, e navegue com `context.push(OutraEntry.path)` (volta para a tela atual) ou `context.go(OutraEntry.path)` (volta para a tela inicial).

### Textos, cores e imagens

- Textos: `S.of(context).chave`
- Cores e tipografia: `context.colors` e `context.typography`
- Imagens: `AppImages.nome`

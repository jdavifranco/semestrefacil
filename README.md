# SemestreFácil

Aplicativo Android para estudantes universitários acompanharem as provas, os trabalhos e as listas do semestre em um só lugar. O estudante importa o PDF do plano de ensino, o app acha as datas das avaliações e o estudante confere tudo antes de salvar.

Projeto de Curso de CSI485 — Engenharia de Software I, UFOP, 2026/2.

| | |
| --- | --- |
| Equipe | João Davi Franco Gonçalves e Vinicius Ferreira de Deus |
| Cliente | estudante de Engenharia de Computação da UFOP (ICEA) |
| Versão | 1.3.0 ([última release](https://github.com/jdavifranco/semestrefacil/releases/latest)) |

## Para avaliar

O guia do avaliador é o [`LEIAME.txt`](LEIAME.txt) (Template 25). Ele traz a instalação, um roteiro de teste para cada caso de uso e as limitações conhecidas.

- **APK:** `SemestreFacil-1.3.0.apk`, na página [Releases](https://github.com/jdavifranco/semestrefacil/releases/latest). Requer Android 7.0 ou mais novo.
- **Plano de ensino fictício** para testar a importação: [`exemplos/plano-de-ensino-exemplo.pdf`](exemplos/plano-de-ensino-exemplo.pdf).

O app começa vazio e guarda tudo no aparelho. Não usa internet nem conta.

## Casos de uso e onde estão no código

Os requisitos são os do documento de requisitos da Etapa 2. A matriz de rastreabilidade completa (Template 24, Etapa 4) traz também a origem de cada requisito e os testes de aceitação.

| Caso de uso | Requisito | Telas em `lib/presentation/screens/` | Casos de uso do domínio |
| --- | --- | --- | --- |
| UC01 Gerenciar atividades | RF01 | `activity_form`; excluir em `activities`; tocar numa atividade em `calendar` abre a edição | `AddActivity`, `GetActivity`, `UpdateActivity`, `DeleteActivity` |
| UC02 Gerenciar disciplinas | RF01 | `disciplines`, com a folha `widgets/discipline_sheet.dart` | `WatchDisciplines`, `AddDiscipline`, `UpdateDiscipline`, `DeleteDiscipline` |
| UC03 Consultar lista de atividades | RF02 | `activities` | `WatchActivities` |
| UC04 Consultar calendário | RF02 | `calendar` | `WatchActivities` |
| UC05 Importar plano de ensino | RF03 | `syllabus_upload`, `syllabus_review` | `PickSyllabusFile`, `ReadSyllabusFile`, `SaveSyllabusActivities` |
| UC06 Configurar lembretes | RF04 | `reminders`; a oferta e o aviso de bloqueio ficam em `activities` | `GetReminderSettings`, `SaveReminderSettings`, `ReminderPermission`, `ScheduleReminders` |
| UC07 Guardar fotos da disciplina | RF05 | `discipline_photos`, com a foto em tela cheia em `photo_viewer_screen.dart` | `WatchPhotos`, `WatchPhotoCounts`, `AddPhotos`, `RecoverPhotos`, `ChangePhotoDate`, `DeletePhoto` |

Dois requisitos não funcionais também aparecem no código:

- **RNF01 (manutenibilidade, outros formatos de PDF):** toda a leitura das datas fica no `SyllabusParser`. Para aceitar outro formato de plano, só essa classe muda (veja [Leitura dos planos de ensino](#leitura-dos-planos-de-ensino)).
- **RNF02 (privacidade e armazenamento local):** os dados ficam num banco local (drift), as fotos ficam numa pasta que só o app vê e o PDF é lido no próprio aparelho. O APK não pede permissão de internet, câmera nem galeria.

## Como rodar

Requer Flutter 3.47 ou mais novo (testado com o 3.50.2), o Android SDK e o JDK 17 ou mais novo.

```
flutter pub get
flutter run                  # no celular ou emulador conectado
flutter test                 # testes automatizados
flutter build apk --release  # gera build/app/outputs/flutter-apk/app-release.apk
```

## Testes

O `flutter test` não precisa de aparelho:

- `test/domain`: o `SyllabusParser`, com linhas no formato dos planos reais e do plano de exemplo, e as regras das disciplinas.
- `test/data`: o banco (drift em memória), os repositórios e a leitura do PDF.
- `test/presentation`: cada tela com o seu bloc, sobre repositórios falsos.
- `test/app_test.dart`: o app inteiro, com a injeção de dependências real, banco em memória e um PDF simulado. Cobre a navegação pelas abas, a importação de um plano, o cadastro de atividades, a exclusão de disciplinas, o idioma e o tema.

Os testes de aceitação com o cliente (Template 22) são manuais e ficam nos documentos da Etapa 4.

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
    blocs/           estado global (MainBloc e RemindersBloc)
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

### Lembretes

O app avisa antes de cada atividade (por padrão, uma semana antes e na véspera, às 8h). Tudo é agendado no próprio aparelho pelo `flutter_local_notifications`, sem servidor.

- O `RemindersBloc` vive enquanto o app está aberto. A cada mudança nas atividades ou nas opções, ele refaz o plano inteiro (`planReminders`, Dart puro) e troca os lembretes agendados pelos novos. Nenhuma tela precisa lembrar de atualizar os lembretes.
- O plano guarda os 200 lembretes mais próximos, porque o Android limita os alarmes por app, e é refeito a cada abertura.
- O estudante decide num cartão na aba Atividades, e só então o Android pede a permissão de notificações. Se ela for negada, o app mostra que os lembretes estão bloqueados e leva às configurações do celular.
- A hora não é exata: o Android pode atrasar o aviso em até uma hora. A hora exata exige uma permissão destinada a despertadores.

### Fotos das disciplinas

- A câmera é a do próprio celular e a galeria é o seletor de fotos do Android, que só entrega ao app o que o estudante escolher. Por isso nenhuma das duas pede permissão.
- O app guarda uma cópia reduzida (até 2560 px) em `photos/`, na pasta de documentos. O banco guarda só o nome do arquivo, a disciplina e o dia.
- Uma foto tirada no app fica com a data de hoje. Uma da galeria fica com a data em que foi tirada (EXIF). Sem essa data, como nas recebidas pelo WhatsApp, fica com a de hoje e o app avisa.
- O Android pode encerrar o app enquanto a câmera está aberta. Ao voltar, o app abre nas fotos da mesma disciplina e salva a foto tirada (`RecoverPhotos`).
- As fotos ficam fora do backup automático do Android (`res/xml/`). Ele aceita até 25 MB por app e, acima disso, não salva nada, nem as disciplinas.

### Leitura dos planos de ensino

O PDF é escolhido pelo seletor do sistema (`file_picker`) e lido no próprio aparelho com o `pdfrx` (PDFium). Nada sai do celular. A leitura tem três partes, cada uma em sua camada:

1. `PdfTextDataSource` (data) remonta as linhas de cada página pela posição das palavras, porque o PDF costuma guardar as tabelas coluna por coluna. As células de uma linha da tabela ficam separadas por três espaços.
2. `SyllabusParser` (domain, Dart puro) acha a disciplina e as datas nessas linhas. Segue o modelo de plano de ensino da UFOP: a tabela de atividades avaliativas e o cronograma. Quando as duas discordam, vale o cronograma e a outra data aparece como aviso na revisão. Para aceitar outro formato de plano, só essa classe muda.
3. A tela de revisão (`SyllabusReviewEntry`) mostra o que foi achado. O estudante desmarca, corrige e só então salva, pelo caso de uso `SaveSyllabusActivities`, que reaproveita a disciplina de mesmo nome ou cria uma nova.

Os testes do parser usam linhas no formato dos planos reais de 2026/2, sem nomes nem e-mails de professores. PDFs digitalizados (só imagem) não têm texto: a tela avisa que as datas desses precisam ser cadastradas à mão.

#### Acertos nos planos reais

Medido em 09/12/2026 com o APK de release (1.1.0) no emulador. As versões seguintes não mudaram as datas encontradas, só o tipo: seminários e apresentações, que vinham como trabalho, têm tipo próprio desde a 1.3.0. Cada plano foi importado até a tela de revisão, sem salvar, e o resultado foi comparado com as avaliações datadas do PDF (tabela de atividades avaliativas e cronograma). Os PDFs não estão no repositório.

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

## Bibliotecas reutilizadas

As versões estão no `pubspec.lock`. O registro de reuso completo, com licenças e motivos, é o Template 21 da Etapa 4.

| Biblioteca | Para quê |
| --- | --- |
| Flutter | Telas e build do APK Android |
| drift (SQLite) | Banco local de disciplinas e atividades, com migrações por versão |
| pdfrx (PDFium) | Ler o PDF no aparelho, com a posição de cada letra na página |
| file_picker | Seletor de arquivos do Android, sem pedir permissão de armazenamento |
| flutter_local_notifications e timezone | Lembretes agendados no aparelho, mantidos depois de reiniciar o celular |
| image_picker | Câmera do celular e seletor de fotos do Android, sem pedir permissão |
| exif | Data em que cada foto da galeria foi tirada |
| flutter_bloc e rxdart | Estado de cada tela (um Cubit por tela) e efeitos únicos, como snackbar e navegação |
| go_router | Navegação e abas da barra inferior |
| get_it e injectable | Injeção de dependências gerada a partir de anotações |
| shared_preferences | Preferência de tema e opções dos lembretes |
| intl e intl_utils | Textos em português e inglês, e datas em português |

## Versões

O MVP foi entregue em incrementos, cada um num pull request.

| Versão | Data | O que mudou |
| --- | --- | --- |
| 1.0.0 | 01/12/2026 | Protótipo: telas de início, atividades, formulário e envio do plano, com dados fictícios só na memória. |
| Incremento 1 ([#1](https://github.com/jdavifranco/semestrefacil/pull/1)) | 08/12/2026 | Banco local, disciplinas, calendário e leitura do PDF do plano de ensino. |
| Incremento 2 ([#3](https://github.com/jdavifranco/semestrefacil/pull/3)) | 10/12/2026 | Filtro por disciplina, quantos dias faltam no calendário, plano de exemplo e Flutter 3.50. |
| 1.1.0, incremento 3 ([#4](https://github.com/jdavifranco/semestrefacil/pull/4)) | 10/12/2026 | Ícone, medição da leitura nos planos reais e LEIAME. Primeira versão do MVP ([release v1.1.0](https://github.com/jdavifranco/semestrefacil/releases/tag/v1.1.0)). |
| 1.2.0 ([#6](https://github.com/jdavifranco/semestrefacil/pull/6)) | 13/12/2026 | Abas na barra inferior, a partir de uma sugestão do cliente: o app abre nas atividades. Importar o plano passou para "Nova disciplina" ([release v1.2.0](https://github.com/jdavifranco/semestrefacil/releases/tag/v1.2.0)). |
| 1.3.0 ([#7](https://github.com/jdavifranco/semestrefacil/pull/7), [#8](https://github.com/jdavifranco/semestrefacil/pull/8) e [#9](https://github.com/jdavifranco/semestrefacil/pull/9)) | 14/12/2026 | Pedidos do cliente na aceitação: botão de revisar em destaque, tipos Seminário, Apresentação e Outro, lembretes por notificação e fotos por disciplina com filtro por data. |

## Como desenvolver

### Geração de código

| Depois de alterar | Rode |
| --- | --- |
| `lib/l10n/*.arb` | `make intl` ou `dart run intl_utils:generate` |
| tabelas do drift ou anotações do injectable | `make build-runner` ou `dart run build_runner build` |
| `assets/images/logo.png` (ícone do app) | `dart pub global activate flutter_launcher_icons` e `dart pub global run flutter_launcher_icons` |

Não edite à mão `lib/generated/` nem arquivos `*.g.dart` e `*.config.dart`.

### Nova tela

Crie `lib/presentation/screens/<tela>/` com:

- `<tela>_entry.dart`: declara `static const path` e fornece o bloc, com as dependências vindas do `getIt()`: `TelaBloc(getIt(), getIt())..init()`.
- `<tela>_bloc.dart`: `Cubit` com `init()` e os métodos da tela.
- `<tela>_state.dart`: estado imutável com `copyWith`.
- `<tela>_effect.dart`: ações únicas, como snackbar e navegação. Só se a tela precisar.
- `<tela>_screen.dart`: a interface.

Depois registre a rota em `NavigationController`, sempre apontando para o `Entry`. As abas da barra inferior (Atividades, Calendário e Disciplinas) são os ramos do `StatefulShellRoute`. As outras telas são rotas de primeiro nível e abrem por cima da barra. Navegue com `context.push(OutraEntry.path)` (o voltar retorna à tela atual) ou `context.go(OutraEntry.path)` (troca de aba e fecha o que estava aberto por cima).

### Nova tabela

Crie o arquivo em `lib/data/database/tables/`, registre a tabela em `AppDatabase`, aumente `schemaVersion`, adicione um bloco `if (from < N)` em `onUpgrade` e rode `make build-runner`. Só os datasources consultam o banco.

### Textos, cores e imagens

- Textos: `S.of(context).chave`
- Cores e tipografia: `context.colors` e `context.typography`
- Imagens: `AppImages.nome`

## Uso de IA

O código do MVP e a documentação deste repositório foram escritos com ajuda do Claude Code (Anthropic). A política de IA da disciplina permite isso com declaração. A declaração completa está no relatório final (Template 13).

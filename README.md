# SemestreFácil

Aplicativo Android para estudantes universitários acompanharem planos de ensino, provas e trabalhos em um só lugar.

## Como rodar

Requer Flutter 3.44 ou mais recente.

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

### Dados de exemplo

Disciplinas, atividades e leitura de PDF ainda são simuladas pelas classes `Mock*Repository`, em `lib/data/`. As alterações ficam só na memória e somem ao fechar o aplicativo. Para trocar por uma implementação real, crie a classe com `@Injectable(as: ...)` ou `@LazySingleton(as: ...)` da mesma interface, apague o mock e rode `make build-runner`.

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

# TaskFlow

Agenda pessoal feita em Flutter para a disciplina da FMU. O app organiza tarefas
por dia, semana, mês ou período escolhido, e guarda tudo num banco SQLite local
no próprio aparelho.

## Requisito atendido

O grupo escolheu **usar banco de dados local ou no servidor**. Aqui o app usa
**SQLite local**, acessado com o pacote `sqflite`. Nada fica só em memória: ao
fechar e abrir o app as tarefas continuam lá.

## Funcionalidades

- **Login e cadastro** com validação (campos vazios, e-mail, senha com no mínimo
  6 caracteres, confirmação e e-mail repetido). Senhas guardadas como hash.
- **Tarefas por usuário:** cada conta vê e altera só as próprias tarefas.
- **Perfil** com nome, e-mail e botão **Sair da conta**.
- **Agenda em quatro visões:**
  - **Dia:** lista do dia com barra de progresso das concluídas.
  - **Semana:** "Todos" mostra a semana inteira agrupada por dia; tocar num dia
    mostra só as tarefas dele. Dias com tarefa ganham um ponto.
  - **Mês:** calendário com marcação nos dias com tarefa e navegação entre meses.
  - **Personalizado:** escolha do primeiro e do último dia.
- **Criar, editar, concluir, reabrir e remover** tarefas (título, data, horário,
  local, categoria, prioridade e lembrete).
- **Situação automática:** concluída, em andamento, atrasada há X tempo ou agendada.
- **Pendentes:** tarefas atrasadas e de hoje, ordenadas por data ou prioridade.
- **Lembretes:** tarefas marcadas com lembrete, separadas em "atenção" (próximos
  60 minutos), em aberto, próximas e concluídas, com filtro de alta prioridade.
- **Busca** por título, local ou categoria.
- Datas, horários e calendários em **português**, com hora no formato 24 h.

## Limitações conhecidas

- O lembrete **não envia notificação** ao celular: ele aparece na aba Lembretes.
- "Esqueci minha senha" apenas orienta a procurar o suporte.
- O login não fica salvo: é preciso entrar a cada vez que o app é aberto.
- Plataformas: feito para **Android** (e iOS). O pacote `sqflite` não funciona
  na web nem no Windows, então nessas plataformas o app para no login.

## Telas

| Tela | Arquivo |
|---|---|
| Abertura (splash) | `lib/telas/tela_splash.dart` |
| Login | `lib/telas/tela_login.dart` |
| Criar conta | `lib/telas/tela_cadastro.dart` |
| Navegação principal (abas) | `lib/telas/tela_principal.dart` |
| Agenda (dia, semana, mês e período) | `lib/telas/tela_agenda.dart` |
| Selecionar período | `lib/telas/tela_periodo.dart` |
| Nova tarefa / editar | `lib/telas/tela_nova_tarefa.dart` |
| Detalhes da tarefa | `lib/telas/tela_detalhes.dart` |
| Pendentes | `lib/telas/tela_pendentes.dart` |
| Lembretes | `lib/telas/tela_lembretes.dart` |
| Busca | `lib/telas/tela_busca.dart` |

## Banco de dados

Arquivo `taskflow.db`, criado na primeira execução por `lib/dados/banco.dart`.
No Android ele fica em `/data/data/com.example.taskflow/databases/taskflow.db`.

```sql
CREATE TABLE usuarios (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nome TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  senha TEXT NOT NULL
);

CREATE TABLE tarefas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  titulo TEXT NOT NULL,
  inicio TEXT NOT NULL,
  fim TEXT,
  local TEXT,
  categoria TEXT,
  prioridade TEXT,
  lembrete INTEGER NOT NULL DEFAULT 0,
  concluida INTEGER NOT NULL DEFAULT 0,
  usuario_id INTEGER REFERENCES usuarios(id)
);
```

- Cada tarefa pertence a um usuário (`usuario_id`). O usuário logado fica em
  `lib/dados/sessao.dart`.
- Na versão 1 do banco as tarefas não tinham dono. Ao atualizar o app, a
  migração para a versão 2 cria a coluna e passa as tarefas antigas para a
  conta de demonstração.
- As senhas não são gravadas em texto puro: são guardadas como hash SHA-256
  (`lib/dados/senha.dart`).
- O acesso ao banco fica nos DAOs:
  - `lib/dados/tarefa_dao.dart`: inserir, atualizar, remover, concluir e as
    consultas por dia, semana, mês e período, sempre filtrando pelo usuário logado.
  - `lib/dados/usuario_dao.dart`: autenticar e cadastrar.
- Na primeira execução o banco já nasce com tarefas de exemplo para a conta de
  demonstração, criadas a partir da data atual, para a agenda não abrir vazia.

## Conta de demonstração

```
e-mail: aluno@fmu.br
senha:  123456
```

Contas novas, criadas pela tela "Criar conta", começam com a agenda vazia.

## Como rodar

Precisa do [Flutter](https://docs.flutter.dev/get-started/install) e do Android
SDK. Com o celular no cabo USB (depuração USB ativada) ou um emulador aberto:

```
flutter pub get
flutter run
```

Para gerar o APK:

```
flutter build apk --release
```

O arquivo sai em `build/app/outputs/flutter-apk/app-release.apk`. Para instalar
no celular, passe o APK para o aparelho, abra pelo gerenciador de arquivos e
autorize a instalação de fonte desconhecida só para esse app.

## Testes

```
flutter analyze
flutter test
```

Cobrem a regra de situação da tarefa (concluída, em andamento, atrasada,
agendada), a conversão do modelo para o formato do banco, os ajudantes de data
e a abertura do app (splash indo para o login).

# Autenticação

Jornada visual de entrada do Otzar. O acesso real à API (JWT, OAuth) ainda não existe: e-mail, senha e os botões sociais passam por stubs locais.

A sessão fica só em memória. Não há token e nada é gravado no dispositivo. Ao encerrar o processo, o usuário volta para o login.

---

# Jornada

```mermaid
flowchart LR
  splash["Marca aparece 1300ms"] --> sobe["Otzar sobe 400ms"]
  sobe --> form[Formulario]
  form -->|200 ou 201| shell[Shell /projetos]
  form -->|400 202 501| form
```

1. **Abertura.** A palavra “Otzar” já aparece inteira, no centro da tela e no tema escuro. Em 1,30 s (`Curves.easeOutCubic`) ela só ganha opacidade. Não há digitação nem cursor.
2. **Subida.** As mesmas letras deslizam, em cerca de 400 ms, até o lugar acima do formulário. O formulário surge junto com esse movimento, também no centro.
3. **Formulário.** Três modos na mesma rota `/login`: login, criar conta e recuperar senha.
4. **Shell.** Status `200` ou `201` permanece visível por 500 ms. A sessão é gravada e o GoRouter faz um fade de 250 ms até `/projetos`.

O tema escuro vale só para esta jornada. O shell continua respeitando a preferência de tema do usuário.

---

# Layout

Uma única coluna, no centro da viewport, com largura máxima de 400 px. Vale para qualquer largura: não há painel lateral nem divisão em 900 px.

```text
        Otzar
     Bem-vindo
   E-mail / Senha
       Entrar
   links e sociais
```

A marca fica acima dos campos. O scroll aparece quando o teclado ou uma altura pequena reduz a área útil.

---

# Formulário

| Modo | Título | Campos | Ação | Links |
| ---- | ------ | ------ | ---- | ----- |
| Login | Bem-vindo | E-mail e senha | Entrar | Esqueci minha senha, Criar conta |
| Criar conta | Criar conta | E-mail e senha | Criar conta | Já tenho conta |
| Recuperar senha | Recuperar senha | E-mail | Enviar | Voltar ao login |

Login e criar conta também mostram Google, Facebook e GitHub. São botões ligados a `SocialAuthRepository`, sem OAuth.

O resultado que não entra no shell aparece numa linha de texto abaixo do botão. Não há SnackBar, toast nem banner.

| Situação | Status | Mensagem | Efeito |
| -------- | ------ | -------- | ------ |
| E-mail com `@` e senha não vazia | 200 | — | Entra no shell |
| Criar conta com os mesmos critérios | 201 | — | Entra no shell |
| E-mail sem `@`, ou senha vazia | 400 | E-mail ou senha inválidos. | Permanece na tela |
| Recuperar senha sem `@` | 400 | Informe um e-mail válido. | Permanece na tela |
| Recuperar senha com e-mail válido | 202 | Instruções enviadas para o e-mail informado. | Permanece na tela |
| Google, Facebook ou GitHub | 501 | Login social ainda não está disponível. | Permanece na tela |

E-mail e senha são considerados depois de `trim`. Editar um campo apaga a mensagem.

---

# Onde plugar a API

A jornada segue as camadas da arquitetura:

```text
AuthPage → AuthController → AuthService → IAuthRepository
```

| Arquivo | Responsabilidade |
| ------- | ---------------- |
| `lib/View/auth_view/auth_page.dart` | Abertura, subida da marca e coluna central |
| `lib/View/auth_view/auth_componentes/auth_stage.dart` | Palavra “Otzar” |
| `lib/View/auth_view/auth_componentes/auth_form.dart` | Campos, ações e mensagem de status |
| `lib/Controller/auth_controller/auth_controller.dart` | Estado do formulário (`AuthFormState`) e sessão pendente |
| `lib/Controller/auth_controller/auth_session_controller.dart` | Sessão corrente (`authSessionProvider`) |
| `lib/Service/auth_service/auth_service.dart` | Escolhe o Repository de e-mail/senha ou social |
| `lib/Repository/auth_repository/auth_repository.dart` | Contrato e stubs |
| `lib/Model/auth_model/` | `AuthIntent`, `AuthSocial`, `AuthResultModel` e `AuthSessionModel` |

`IAuthRepository.signIn()` é o contrato. Hoje o `AuthService` usa os stubs `EmailPasswordAuthRepository` e `SocialAuthRepository`. Uma implementação real (ex.: `HttpAuthRepository`) substitui esses stubs e devolve `AuthResultModel` com o status HTTP e, quando houver acesso, a `AuthSessionModel`.

O redirect está em `appRouterProvider` (`lib/Service/routes.dart`): sem sessão, as rotas do shell voltam para `/login`; com sessão, `/login` vai para `/projetos`.

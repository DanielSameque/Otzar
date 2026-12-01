# Login — comportamento atual

A jornada de entrada é minimalista e escura. O nome **Otzar** é o único elemento de marca. O formulário de credenciais fica abaixo dele, no centro da tela.

A tela é uma coluna centralizada: a marca, os campos e as ações.

---

# Abertura

- A palavra “Otzar” entra inteira, por opacidade, no centro da tela.
- Duração: **1,30 s**, `Curves.easeOutCubic`.
- Tema escuro. Sem formulário durante esse intervalo.

# Subida

- As mesmas letras deslizam em cerca de **400 ms** até ficarem acima dos campos.
- O formulário aparece junto com esse movimento.

# Formulário

Coluna única, centralizada, largura máxima de 400 px, em qualquer largura de tela.

- Título: **Bem-vindo**, **Criar conta** ou **Recuperar senha**.
- Campos de e-mail e senha (a recuperação pede só o e-mail).
- Botão primário: **Entrar**, **Criar conta** ou **Enviar**.
- Links: **Esqueci minha senha**, **Criar conta**, **Já tenho conta**, **Voltar ao login**.
- Google, Facebook e GitHub, sem OAuth real.

Quando a tentativa não entra no shell, uma linha de texto abaixo do botão explica o resultado. Não há SnackBar.

| Status | Mensagem |
| ------ | -------- |
| 400 no login ou na criação | E-mail ou senha inválidos. |
| 400 na recuperação | Informe um e-mail válido. |
| 202 | Instruções enviadas para o e-mail informado. |
| 501 | Login social ainda não está disponível. |

Status `200` ou `201` espera 500 ms e segue para `/projetos`.

O contrato e os arquivos estão em [`autenticacao.md`](autenticacao.md).

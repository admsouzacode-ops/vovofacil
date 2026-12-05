# Ficha da Play Store (pt-BR) — provisória

Não publicar esta ficha, nem gerar o ícone 512×512 nem o gráfico de recursos
1024×500, até o nome final e o `applicationId` final chegarem.

Nome provisório: **VovôFácil** (`AppConfig.appName`).
Pacote provisório: `com.souzacode.vovofacil` (só em `android/app/build.gradle.kts`).

## Título

VovôFácil

## Descrição curta (máx. 80 caracteres)

Botões enormes para emergência, remédios e avisar a família.

(60 caracteres.)

## Descrição completa

O VovôFácil é um aplicativo simples, com letras grandes e botões grandes.

Dá para:

- Ligar para a família, ou para o SAMU (192), com uma confirmação antes.
- Avisar “Estou bem hoje”.
- Guardar horários de remédio e receber um aviso no celular.
- Guardar até cinco telefones, digitados na hora. Não lemos a agenda.

Não precisa de conta. Os nomes, telefones, remédios e avisos de “estou bem”
ficam só neste celular. Não há anúncio e não há servidor nosso.

Ligar abre o discador do telefone. A mensagem abre o WhatsApp ou o
compartilhar do Android. O envio é sempre uma escolha de quem está usando.

O aviso de remédio pode chegar alguns minutos depois do horário.

Este aplicativo não faz diagnóstico, não receita remédio e não substitui o
médico nem o SAMU. Em uma emergência grave, ligue 192.

Contato: contato@souzacode.com.br
Política de privacidade: publicar `docs/privacy-policy.html` (veja o README).

## Categoria

**Saúde e fitness** (Health & Fitness).

Não usar a categoria Medical. O app não diagnostica, não trata e não é um
dispositivo médico. É um organizador pessoal: ligação, check-in e lembrete.

## Classificação de conteúdo (notas para o questionário)

- Violência: não.
- Sexualidade: não.
- Linguagem imprópria: não.
- Medo, apostas, compras, anúncios: não.
- Interação entre usuários do app: não. Não há chat, perfil público nem
  conteúdo publicado para outras pessoas dentro do app.
- Localização: o app não pede nem usa.
- O usuário pode digitar o nome de um remédio para um lembrete pessoal. O app
  não traz conteúdo sobre drogas, álcool ou tabaco.
- Compartilhar com a família abre outro aplicativo (WhatsApp ou a folha de
  compartilhar). Isso não é uma rede social deste app.

## Data safety (respostas sugeridas para a v1)

- Coleta dados? **Não.**
- Compartilha dados? **Não.**
- Dados criptografados em trânsito: não se aplica, porque não há transmissão
  nossa.
- Os usuários podem pedir exclusão: apagar o app apaga os dados locais. Não
  temos cópia.
- Conta obrigatória: não.
- Anúncios: não.
- Tipos de dados (nome, telefone, saúde): ficam no aparelho e não são
  enviados a nós. No formulário, isso é “não coletado”.
- Microfone: não usado. Reconhecimento de voz ficou de fora de propósito.
- Abrir o discador, o WhatsApp ou a folha de compartilhar entrega o texto ao
  aplicativo que a pessoa escolheu. Quem envia é esse aplicativo, depois de
  um toque explícito.

Se uma versão futura avisar a família por servidor (FCM), esta ficha e a
política de privacidade precisam mudar antes da publicação.

## Gráficos

Ainda não gerar:

- ícone da Play Store 512×512
- feature graphic 1024×500
- capturas de tela da loja

O ícone do aplicativo no Android é um coração branco em fundo verde, sem o
nome, para não precisar ser refeito só por causa do rename.

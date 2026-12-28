# Butterfly GO!

Aplicativo móvel para colecionar fotos de borboletas e outros insetos encontrados em caminhadas.

O aplicativo usa Flutter e Supabase Auth com Google (OAuth e PKCE). Após o primeiro login, informe o nome de preferência e, se desejar, escolha uma foto da galeria. Toque no avatar para editar o perfil, abrir **Sobre o Butterfly GO!** ou escolher **Sair da conta** neste aparelho. O visor usa a câmera do aparelho, sem áudio. Cada conta tem sua coleção local, sincronizada com a tabela `cards` e o bucket privado `insect-photos`.

## Configuração

- No Supabase, habilite o Google, permita novos cadastros e adicione `com.bruddecor.butterflygo://login-callback/` em Authentication → URL Configuration → Redirect URLs.
- No cliente OAuth Web do Google, autorize o callback HTTPS exibido pelo provedor Google no Supabase. Adicione usuários de teste se necessário.
- O banco precisa da tabela `profiles` com RLS por `id = auth.uid()` e do bucket privado `avatars` com acesso à pasta do usuário e suporte a PNG.
- Para desenvolvimento, copie `.env.example` para `.env` e preencha apenas a URL e a chave publicável. No GitHub Actions, configure os mesmos nomes em Settings → Secrets and variables → Actions → Variables. Esses valores são incorporados ao aplicativo. Nunca use chaves administrativas.
- O primeiro login e a configuração do perfil exigem conexão. Com sessão restaurada pelo SDK e perfil já salvo no aparelho, a coleção pode ser usada offline.

## Como executar

1. Instale o [Flutter SDK](https://docs.flutter.dev/get-started/install) e adicione `flutter` ao PATH. A base foi gerada com Flutter 3.32.8.
2. Para Android, configure o Android SDK e inicie um emulador ou conecte um aparelho com depuração USB. Para iOS, use macOS com Xcode e abra o Simulator.
3. Na raiz do projeto, execute os comandos abaixo. Confira no primeiro comando se há pendências para a plataforma escolhida.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run --dart-define-from-file=.env
```

Se houver vários dispositivos, use `flutter run --dart-define-from-file=.env -d ID`, substituindo `ID` pelo identificador listado. Faça login com Google, configure seu perfil, abra e recolha a coleção, toque na câmera e volte pelo X. Pressione `q` no terminal para encerrar.

## Verificação

```sh
flutter analyze
flutter test
```

Os testes usam sessões e respostas HTTP simuladas. No aparelho, verifique o retorno do Google, o cadastro com e sem foto, a edição, a reabertura com sessão persistida e a saída. Confirme o isolamento das fotos e dos perfis com duas contas.

## Referência

*Butterfly GO! — Documentação do Software.pdf*, de Bruna Tironi, fornecido com a tarefa. Este setup prepara a base para RNF008 (Android e iOS) e apoia RNF002 (usabilidade) e RNF003 (segurança). A validação completa desses requisitos depende das próximas etapas.

## Testar a câmera em aparelho físico

1. Abra a câmera pela home. Negue a permissão e confira a mensagem. Autorize a câmera nas configurações do aparelho se o sistema bloquear novos pedidos.
2. Toque para uma foto ou mantenha pressionado para fotos sucessivas. A velocidade depende do aparelho. Feche pelo X e confira que nenhum card apareceu.
3. Repita, toque na miniatura favorita e em **Usar esta foto**. Escolha a categoria e confirme em **Adicionar à coleção**. Deve aparecer um único card com “adicionar título”. Toque no lápis, escreva o título e salve, mesmo sem internet.
4. Repita em modo avião. Reabra o app e confira a foto local e o símbolo de envio pendente. Reconecte e mantenha a home aberta. O app tenta novamente a cada 30 segundos. Verifique se o símbolo desaparece e se o card aparece uma única vez ao acessar a conta em outro aparelho. Evite desinstalar ou limpar os dados enquanto houver envios pendentes.

As capturas em [docs/telas](docs/telas) usam uma câmera simulada com a foto da floresta durante os testes de interface.

## Meu álbum de flores

1. Toque na flor amarela ao lado da saudação e em **Adicionar foto**. Cancele a seleção e confira que o álbum continua vazio.
2. Escolha uma foto da galeria. Toque na miniatura e use a pinça para ampliar. Volte à home e confira que a coleção de bichinhos permanece igual.
3. Adicione uma foto offline, reabra o app na mesma conta e confira se a miniatura com a nuvem permanece. Reconecte e verifique se o símbolo desaparece. Em outro aparelho com a mesma conta, confira se a foto aparece uma vez.

O app preserva os bytes entregues pela galeria do aparelho, inclusive eventuais metadados EXIF de localização. O seletor do sistema pode converter formatos antes da entrega. O dispositivo precisa reconhecer a imagem e o bucket precisa aceitar seu tamanho e tipo para o envio.

O mosaico mantém as proporções, sem espaçamento entre fotos. A altura das fileiras é limitada a dois terços da largura do mosaico. Só a última pode ficar incompleta. Para testar, misture fotos verticais, quadradas e panorâmicas. Abra uma foto, toque em **Recortar**, arraste os cantos ou mova a seleção. **Salvar** atualiza a mesma foto no álbum com o recorte em PNG. O arquivo da galeria do aparelho permanece intacto. **Cancelar** deixa o álbum como estava.

A data registrada é a da importação. A sincronização usa a tabela `flower_photos` e o bucket privado `flower-photos`, separados da coleção.

Nas capturas do álbum, a [foto de demonstração](https://www.flickr.com/photos/vultilion/6056698931/) é creditada a danielbuechele conforme a distribuição do scikit-learn, sob [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). O mosaico de teste inclui recortes manuais da mesma imagem para demonstrar proporções diferentes. A foto não acompanha o aplicativo.

## Versículo da home (RF014 e RNF012)

O Butterfly GO! usa a NVI em português (YouVersion, ID 129) para uso gratuito e não comercial. A função autenticada entrega um versículo integral de cada vez. A última linha reúne © Biblica e YouVersion. Toque em © Biblica para consultar o aviso integral e o link da editora ou em YouVersion para abrir a passagem. Em telas pequenas, role o conteúdo do cartão se necessário. As capturas [compacta](docs/telas/versiculo-compacto.png) e [padrão](docs/telas/versiculo-demo.png) usam dados fictícios.

1. No Supabase do projeto, abra **Edge Functions → Secrets**. Cadastre `YOUVERSION_APP_KEY` com a App Key da YouVersion. Nunca coloque o valor no Dart, .env do Flutter, GitHub Actions, logs ou APK.
2. Abra **Edge Functions → Deploy a new function → Via Editor**. Crie `verse` e substitua o conteúdo de `index.ts` pelo [arquivo da função](supabase/functions/verse/index.ts). A função usa as variáveis nativas SUPABASE_URL e SUPABASE_ANON_KEY e valida a sessão com o Supabase Auth antes de consultar a YouVersion. Não requer service_role.
3. Publique a função. Em projetos com assinatura JWT assimétrica, se o gateway rejeitar tokens válidos, confira a opção **Verify JWT with legacy secret**. A verificação de sessão no código é indispensável mesmo quando a verificação legada não é usada.
4. No GitHub, em **Settings → Secrets and variables → Actions → Variables**, mantenha somente a configuração pública do aplicativo, `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`. Remova qualquer variável anterior da YouVersion. Se a App Key já entrou em um APK, revogue-a e gere outra.
5. Após a aprovação, faça login no APK integrado. Confira texto e referência com a edição 129, os dois links e o aviso de direitos autorais. Reabra a home e confira a mudança de referência. Sem rede, use a opção de tentar novamente após reconectar.

O cartão recebe um `VerseProvider` injetado pela home. Ao pausar o app, o cartão descarta a passagem e ignora respostas em trânsito. Ao retomar, solicita outra passagem. O adaptador NviProvider consulta a função com a sessão do usuário. A função sorteia entre referências selecionadas e só devolve passagens inteiras. Apenas o código da última referência fica nas preferências. Não há cache de texto ou leitura bíblica offline. As respostas da função usam Cache-Control no-store. Não habilite logs de corpos de requisição, cabeçalhos ou respostas.

Testes sem credenciais reais com `flutter test` e `node --test supabase/tests/verse.test.mjs` (Node 24). As simulações não confirmam o acesso real, formato de resposta ou cumprimento da licença.


### Interrupção do acesso

Em caso de término da licença, remova `YOUVERSION_APP_KEY` de **Edge Functions → Secrets** e desative a função `verse`. Revogue a chave no portal. A função sem chave recusa novas consultas. Uma passagem já exibida sai da interface ao pausar o app ou sair da home. Não há remoção instantânea em aparelhos já abertos. Verifique também a remoção de eventuais cópias externas. A decisão de usar o intermediário é do projeto e não constitui confirmação contratual da Biblica.

## Abrir, editar e apagar

Antes de usar esta versão, execute [a migração das anotações](supabase/migrations/20261228000100_card_notes.sql) no SQL Editor do Supabase. A coluna usa as políticas de acesso já definidas em `cards`.

- No fim do card, abra **Minhas anotações** pelo lápis. Em modo avião, salve um texto e reabra o app para conferir. Reconecte para sincronizar. Para limpar a anotação, salve o campo vazio.
- [Identificar com IA](docs/identificacao.md) exige um card sincronizado, confirmação de envio e revisão antes de aplicar a sugestão. Requer configuração no Supabase.

- Toque na alça da coleção ou arraste-a para cima. A folha chega ao topo da área útil. Role a grade para ver os cards que não couberem. Arraste a alça para baixo para recolher.
- Toque na imagem do card para ver o título, a descrição e a foto em um visor quadrado. Arraste a foto ou use dois dedos para ampliar sem alterar o arquivo. O lápis nessa tela permite editar os dois campos offline. O lápis da grade continua editando o título.
- Para apagar um card ou uma foto do álbum de flores, abra a imagem, toque na lixeira e confirme em **Apagar**. **Cancelar** mantém o item. Apagar um card remove também seu título, sua descrição e suas anotações. O app não remove a foto da galeria do celular.
- A exclusão fica registrada no aparelho até que o Supabase confirme a remoção. Se estiver offline, reconecte e mantenha o app aberto para sincronizar. Antes de limpar dados ou desinstalar, confira se os envios e as exclusões chegaram ao servidor.

## Compartilhar um card (RF008)

Abra o card e toque em **Criar lembrança com moldura** abaixo da foto. Escolha Polaroid, Bosque, Orvalho ou uma das três opções para Stories e arraste a foto para enquadrar. [Story · Jardim](docs/telas/story-Jardim.png) usa um arco e a flor amarela. [Story · Luar](docs/telas/story-Luar.png) preenche a tela com a foto. Os Stories exportam em 1080 × 1920 px (9:16). A data é opcional e usa o horário local da captura registrado no card. Os modelos individuais incluem a foto enquadrada, o título se preenchido e a marca do app. Anotações e descrição ficam fora da imagem.

Em [Story · Colagem](docs/telas/story-colagem.png), a foto do card ocupa a diagonal superior esquerda e inferior direita. Toque nos espaços 2 e 3 para [escolher uma foto](docs/telas/colagem-fotos.png) da galeria do celular, de **Bichinhos** ou de **Flores**. As imagens externas são usadas apenas na montagem. Cancelar a seleção mantém a foto anterior. Arraste ou use dois dedos para ajustar cada enquadramento. A data opcional é a do card. Depois de preencher os dois espaços extras, salve ou compartilhe o Story.

O [editor](docs/telas/editor-colagem.png) oferece doze cores para Colagem e [Luar](docs/telas/luar-lavanda.png). Mata preserva o verde original. A escolha vale para os dois modelos durante a edição. Os arquivos originais permanecem intactos.

As prévias usam fotos de demonstração recortadas para os quadros. Fontes das fotos externas: [borboleta do OpenCV](https://github.com/opencv/opencv/blob/4.x/samples/data/butterfly.jpg) e [flor de vultilion, via scikit-learn](https://www.flickr.com/photos/vultilion/6056698931/) ([CC BY 2.0](https://creativecommons.org/licenses/by/2.0/)).

Use **Salvar na galeria** para gravar uma cópia com nome automático em Fotos (iOS) ou na galeria (Android). No Android 10 ou mais recente, procure em Pictures/Butterfly GO. No iOS e em versões antigas do Android, permita salvar fotos quando o sistema solicitar. A opção **Compartilhar** abre o menu do sistema separadamente. A sugestão **Criar** após um print depende da notificação do sistema (Android 14 ou posterior e iOS). O app não lê o print. No Android, teste com os botões físicos de captura. O sistema pode exibir um aviso de detecção.


## Apoio no teste privado

Em **Actions → APK de debug → Run workflow**, a entrada opcional `pix` habilita o botão **Copiar chave Pix** em **Sobre o Butterfly GO!** para aquele APK. Como o repositório é público, trate a chave como pública. Qualquer pessoa que baixar o APK pode vê-la. Para desenvolvimento, use `--dart-define=BUTTERFLY_PIX=teste@example.org`. Sem a entrada, inclusive nos builds automáticos, aparece apenas a apresentação. Copiar a chave não inicia um pagamento e nenhuma função depende de contribuição.

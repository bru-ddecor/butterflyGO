# Butterfly GO!

Aplicativo móvel para colecionar fotos de borboletas e outros insetos encontrados em caminhadas.

O aplicativo usa Flutter e Supabase Auth com Google (OAuth e PKCE). Após o primeiro login, informe o nome de preferência e, se desejar, escolha uma foto da galeria. Toque no avatar para editar o perfil ou sair. O visor usa a câmera do aparelho, sem áudio. Cada conta tem sua coleção local, sincronizada com a tabela `cards` e o bucket privado `insect-photos`.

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

1. Toque no buquê ao lado da saudação e em **Adicionar foto**. Cancele a seleção e confira que o álbum continua vazio.
2. Escolha uma foto da galeria. Toque na miniatura e use a pinça para ampliar. Volte à home e confira que a coleção de bichinhos permanece igual.
3. Adicione uma foto offline, reabra o app na mesma conta e confira se a miniatura com a nuvem permanece. Reconecte e verifique se o símbolo desaparece. Em outro aparelho com a mesma conta, confira se a foto aparece uma vez.

O app preserva os bytes entregues pela galeria do aparelho, inclusive eventuais metadados EXIF de localização. O seletor do sistema pode converter formatos antes da entrega. O dispositivo precisa reconhecer a imagem e o bucket precisa aceitar seu tamanho e tipo para o envio.

O mosaico mantém as proporções, sem espaçamento entre fotos. A altura das fileiras é limitada a dois terços da largura do mosaico. Só a última pode ficar incompleta. Para testar, misture fotos verticais, quadradas e panorâmicas. Abra uma foto, toque em **Recortar**, arraste os cantos ou mova a seleção. **Salvar** atualiza a mesma foto no álbum com o recorte em PNG. O arquivo da galeria do aparelho permanece intacto. **Cancelar** deixa o álbum como estava.

A data registrada é a da importação. A sincronização usa a tabela `flower_photos` e o bucket privado `flower-photos`, separados da coleção.

Nas capturas do álbum, a [foto de demonstração](https://www.flickr.com/photos/vultilion/6056698931/) é creditada a danielbuechele conforme a distribuição do scikit-learn, sob [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). O mosaico de teste inclui recortes manuais da mesma imagem para demonstrar proporções diferentes. A foto não acompanha o aplicativo.

## Versículo da home (RF014 e RNF012)

O app consulta a [YouVersion Platform](https://platform.youversion.com/) ao criar a home. Sorteia referências dos dois Testamentos, selecionadas pela compreensão fora do capítulo. Dá prioridade à ARC e aceita a NTLH como alternativa. Guarda apenas a última referência para evitar repetição consecutiva. Sem configuração, sem resposta válida ou sem rede, permanece o exemplo de Salmos 23:1.

Antes de ativar, registre o app e confira as versões autorizadas, atribuição e condições de uso. Use apenas uma App Key autorizada para distribuição no cliente móvel. Configure `YOUVERSION_APP_KEY` no arquivo local ignorado ou em **Settings → Secrets and variables → Actions → Variables** no GitHub. O valor entra no APK e pode ser extraído. Nunca use uma credencial confidencial nesse campo.

Para validar, abra a home com internet, confira a referência e a sigla da tradução, feche e reabra o app. A referência deve mudar. Abrir a folha da coleção não deve mudar o versículo. Repita sem rede para verificar o exemplo local. O teste automatizado usa respostas simuladas e não comprova a licença nem a disponibilidade real.

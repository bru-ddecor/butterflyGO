# Butterfly GO!

Aplicativo móvel para colecionar fotos de borboletas e outros insetos encontrados em caminhadas.

O aplicativo usa Flutter e Supabase Auth com Google (OAuth e PKCE). Após o primeiro login, informe o nome de preferência e, se desejar, escolha uma foto da galeria. Toque no avatar para editar o perfil ou sair. A coleção e o visor da câmera ainda são protótipos.

## Configuração

- No Supabase, habilite o Google, permita novos cadastros e adicione `com.bruddecor.butterflygo://login-callback/` em Authentication → URL Configuration → Redirect URLs.
- No cliente OAuth Web do Google, autorize o callback HTTPS exibido pelo provedor Google no Supabase. Adicione usuários de teste se necessário.
- O banco precisa da tabela `profiles` com RLS por `id = auth.uid()` e do bucket privado `avatars` com acesso à pasta do usuário e suporte a PNG.
- Para desenvolvimento, copie `.env.example` para `.env` e preencha apenas a URL e a chave publicável. No GitHub Actions, configure os mesmos nomes em Settings → Secrets and variables → Actions → Variables. Esses valores são incorporados ao aplicativo. Nunca use chaves administrativas.
- O login e a consulta do perfil exigem conexão. A sessão é restaurada pelo SDK.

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

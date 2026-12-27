# Butterfly GO!

Aplicativo móvel para colecionar fotos de borboletas e outros insetos encontrados em caminhadas.

Esta primeira versão exibe apenas **Butterfly GO!** sobre fundo claro. O tema usa verde (`#2E7D33`) e azul-marinho (`#0D1A59`).

## Tecnologias

Flutter e Dart compartilham o código de interface entre Android e iOS.
O projeto prevê Supabase para autenticação, banco de dados e fotos, armazenamento local com sincronização e APIs de identificação visual sob demanda, curiosidades e versículos. Essas integrações ficam para etapas futuras. A tela provisória funciona sem credenciais e sem arquivo `.env`.

## Como executar

1. Instale o [Flutter SDK](https://docs.flutter.dev/get-started/install) e adicione `flutter` ao PATH. A base foi gerada com Flutter 3.32.8.
2. Para Android, configure o Android SDK e inicie um emulador ou conecte um aparelho com depuração USB. Para iOS, use macOS com Xcode e abra o Simulator.
3. Na raiz do projeto, execute os comandos abaixo. Confira no primeiro comando se há pendências para a plataforma escolhida.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run
```

Se houver vários dispositivos, use `flutter run -d ID`, substituindo `ID` pelo identificador listado. Confira se o nome aparece centralizado. Pressione `q` no terminal para encerrar.

## Verificação

```sh
flutter analyze
flutter test
```

O teste de widget renderiza a tela provisória e confere o nome e as cores do tema.

## Referência

*Butterfly GO! — Documentação do Software.pdf*, de Bruna Tironi, fornecido com a tarefa. Este setup prepara a base para RNF008 (Android e iOS) e apoia RNF002 (usabilidade) e RNF003 (segurança). A validação completa desses requisitos depende das próximas etapas.

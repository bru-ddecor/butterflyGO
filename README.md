# Butterfly GO!

Aplicativo móvel para colecionar fotos de borboletas e outros insetos encontrados em caminhadas.

O protótipo inclui splash, cadastro simulado, home com coleção vazia e visor de câmera estático. O tema usa verde (#93AB70), verde escuro (#313B28) e azul claro (#D1EFF9).

## Tecnologias

Flutter e Dart compartilham o código de interface entre Android e iOS.
O projeto prevê Supabase para autenticação, banco de dados e fotos, armazenamento local com sincronização e APIs de identificação visual sob demanda, curiosidades e versículos. Essas integrações ficam para etapas futuras. O protótipo funciona sem credenciais e sem arquivo `.env`.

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

Se houver vários dispositivos, use `flutter run -d ID`, substituindo `ID` pelo identificador listado. Toque em Google, abra e recolha a coleção, toque na câmera e volte pelo X. Pressione `q` no terminal para encerrar.

## Verificação

```sh
flutter analyze
flutter test
```

Os testes verificam saudação, navegação e folha da coleção em dois tamanhos de tela.

## Referência

*Butterfly GO! — Documentação do Software.pdf*, de Bruna Tironi, fornecido com a tarefa. Este setup prepara a base para RNF008 (Android e iOS) e apoia RNF002 (usabilidade) e RNF003 (segurança). A validação completa desses requisitos depende das próximas etapas.

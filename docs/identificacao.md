# Identificar com IA · RF006, RF007 e RF016

No card sincronizado, tocar ou pressionar o robô consulta apenas a cota. Só a confirmação envia a foto. Uma chamada de visão produz título, nome popular, nome científico opcional, confiança, categoria sugerida, descrição e curiosidades em português. A pessoa decide se aplica a sugestão e pode editar pelo lápis. Voltar descarta a sugestão. Um envio já iniciado pode consumir uma tentativa mesmo após cancelamento ou falha.

## Se o SQL Editor retornar 42P07

A relação já existe. Não repita a migração nem exclua a tabela. Em uma consulta nova execute apenas a [verificação de leitura](../supabase/checks/identification.sql). Ela consulta o catálogo do PostgreSQL e compara a estrutura e as funções com a versão aprovada. Sete linhas OK permitem seguir para a função identify. Se aparecer REVISAR, envie apenas os itens e resultados para diagnóstico. Diferenças de formatação nas funções também podem gerar REVISAR. O diagnóstico não testa a chave nem a publicação da Edge Function.

## Ativação pela responsável

1. No [Google AI Studio](https://aistudio.google.com/api-keys), entre em **API keys → Create API key**. Crie ou selecione um projeto exclusivo do app sem ativar faturamento. Confirme o Free Tier e a disponibilidade do modelo em **Dashboard → Rate limits**. Restrinja a chave à Gemini API nas configurações da chave quando disponível.
2. No projeto Supabase, abra **SQL Editor → New query**. Revise e execute uma única vez a [migração inteira](../supabase/migrations/20261229000100_identification_budget.sql). Ela cria o registro privado de tentativas e duas funções de acesso exclusivo do servidor. Preserva cards, categorias e buckets.
3. Em **Edge Functions → Deploy a new function → Via Editor**, nomeie a função `identify`. Substitua todo o arquivo index.ts pelo [código da função](../supabase/functions/identify/index.ts) e publique. A função verifica a sessão no Auth mesmo se a validação JWT legada do gateway precisar ser desativada por incompatibilidade com chaves assimétricas. Usa as variáveis padrão do Supabase para Auth, Storage e RPC.
4. Em **Edge Functions → Secrets → Add new secret**, use `GEMINI_API_KEY` em Name e cole a chave do Google somente em Value. Salve. Nunca envie em conversa, SQL, Flutter, GitHub Actions ou arquivos de configuração do cliente. Sem chave a identificação fica indisponível. Para suspender, salve `AI_ENABLED` com valor `false`. Para reativar use `true`.
5. Na mesma área de Secrets é possível alterar cada padrão abaixo. Confirme o modelo disponível no projeto antes do primeiro envio.

| Configuração | Padrão | Decisão |
|---|---|---|
| GEMINI_MODEL | gemini-3.5-flash-lite | Modelo indicado pela autora, a confirmar no projeto |
| AI_USER_DAILY | 5 | Por conta, à meia-noite de São Paulo, convertida para a hora do aparelho |
| AI_PROJECT_DAILY | 10 | Duas pessoas com cinco tentativas cada, à meia-noite do Pacífico |
| AI_PROJECT_RPM | 2 | Duas tentativas em 60 segundos para conter rajadas no piloto |

Os tetos são internos. Os limites reais dependem do projeto, modelo e plano. Confira RPM, RPD e TPM no painel e reserve margem para outros usos. O app não mede TPM. Um 429 ou RESOURCE_EXHAUSTED suspende tentativas temporariamente sem prometer horário de retorno. Não há repetição automática.

## Privacidade e qualidade

O plano gratuito permite que o Google use o conteúdo para melhorar produtos. O aviso vem antes da confirmação. Evite fotos com pessoas ou informações pessoais. A função envia a imagem JPEG armazenada (até 8 MiB), inclusive eventuais metadados, e instruções fixas. Nome do perfil e anotações ficam fora do pedido. Incluir esse tratamento na política de privacidade antes da publicação.

A função lê o card e a foto com a sessão da pessoa, confere titular e caminho e reserva a tentativa sob bloqueio no PostgreSQL. A tabela privada guarda identificadores e horários, sem imagens ou respostas. Tentativas com mais de dois dias são limpas em nova reserva. A credencial privilegiada fica no servidor para controle da cota.

O adaptador Gemini implementa VisionProvider. A validação rejeita respostas incompletas ou inválidas. A confiança é estimada pelo modelo, sem validação taxonômica independente. Com confiança baixa, o card mostra um ícone e “Não foi possível identificar” enquanto está aberto. O aviso não é salvo como descrição. Um título vazio mostra “adicione um título”. Textos existentes são preservados e é possível tentar novamente quando houver cota. O campo científico só é aceito com confiança alta. A categoria pode ser nula em caso de dúvida ou bichinho fora do modelo. A aplicação grava título e descrição, preservando categoria original e anotações.

## Validação

- Rode `flutter analyze`, `flutter test` e `node --test supabase/tests/*.test.mjs` com Node 24. O [teste SQL](../supabase/tests/identification_budget.sql) é para banco descartável com a migração aplicada.
- Em ambiente de teste, abra um card sincronizado, confira a cota e volte. Confirme que o saldo não mudou. Envie uma foto sem dados pessoais, revise, aplique, edite e reabra. Confira as anotações. Repita cancelando antes de aplicar e confira que o texto anterior permanece.
- Para testar esgotamento use AI_USER_DAILY igual a 1 em projeto de teste. Após o envio confira a barra cheia e a renovação. Restaure o limite original.
- Capturas em docs/telas/ia-*.png usam respostas e relógio de teste. A integração externa depende da ativação e de teste real.

Referências fornecidas pela autora em 28/12/2026 — [preços](https://ai.google.dev/gemini-api/docs/pricing), [limites](https://ai.google.dev/gemini-api/docs/rate-limits) e [entrada de imagens](https://ai.google.dev/gemini-api/docs/image-understanding).

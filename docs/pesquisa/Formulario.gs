// Cole este arquivo em um projeto vazio do Google Apps Script.
// Execute criarFormulario. O formulário fica em rascunho para revisão.
function criarFormulario() {
  const props = PropertiesService.getUserProperties();
  const existente = props.getProperty('formularioBeta');
  if (existente) {
    console.log('Abrir formulário já criado — ' + existente);
    return;
  }

  const form = FormApp.create('Butterfly GO! 🦋 Como foi seu teste?', false);
  form.setCollectEmail(false)
      .setProgressBar(true)
      .setPublishingSummary(false)
      .setDescription('Obrigada por testar o Butterfly GO! Suas respostas vão orientar as próximas melhorias. Leva cerca de 2 minutos. Escolha uma alternativa por pergunta. Se não chegou a experimentar um recurso, marque “Não testei”. Não pedimos nome nem e-mail.')
      .setConfirmationMessage('Obrigada por compartilhar sua experiência! 🌼 — Bruna Tironi');

  const entrada = form.addMultipleChoiceItem()
      .setTitle('Até onde você conseguiu chegar?').setRequired(true);
  const teste = form.addPageBreakItem().setTitle('Sua experiência no app');
  entrada.setChoices([
    entrada.createChoice('Cheguei à tela inicial com a câmera e a coleção', teste),
    ...['Não consegui instalar', 'Instalei, mas o app não abriu',
        'Parei na entrada com Google', 'Parei na configuração do perfil',
        'Interrompi o teste antes de chegar à tela inicial por outro motivo']
        .map(opcao => entrada.createChoice(opcao, FormApp.PageNavigationType.SUBMIT))
  ]);

  function pergunta(titulo, opcoes) {
    form.addMultipleChoiceItem().setTitle(titulo).setChoiceValues(opcoes).setRequired(true);
  }
  const tarefa = ['Consegui de primeira', 'Consegui depois de tentar mais vezes',
    'Consegui com ajuda', 'Tentei e não consegui', 'Não testei'];

  pergunta('Ao ver a tela inicial, ficou claro o que fazer primeiro?',
    ['Sim, de imediato', 'Sim, depois de explorar um pouco', 'Só depois de receber ajuda', 'Não ficou claro']);
  pergunta('Como foi fotografar um bichinho pelo app?', tarefa);
  pergunta('Como foi escolher uma foto da sequência e salvá-la na coleção?', tarefa);
  pergunta('Como foi encontrar um card salvo e abri-lo para ver os detalhes?', tarefa);
  pergunta('Como foi salvar uma anotação no card?', tarefa);
  pergunta('Como foi adicionar uma foto ao álbum de flores?', tarefa);
  pergunta('Como foi compartilhar uma foto com moldura?', tarefa);
  pergunta('Como foi ler o versículo na tela inicial?',
    ['Muito fácil', 'Fácil', 'Nem fácil nem difícil', 'Difícil', 'Muito difícil', 'Não tentei ler']);
  pergunta('Qual problema técnico mais atrapalhou seu teste?',
    ['Não percebi problemas técnicos', 'Lentidão', 'O app travou ou fechou',
     'A câmera falhou', 'Uma foto ou alteração não apareceu depois de salvar',
     'O compartilhamento falhou', 'Outro problema técnico']);
  pergunta('Se você pudesse escolher uma melhoria para a próxima versão, qual seria?',
    ['Facilitar a entrada e a configuração do perfil', 'Melhorar a câmera e a escolha da foto',
     'Facilitar a organização dos cards', 'Melhorar o álbum de flores',
     'Melhorar as molduras e o compartilhamento', 'Facilitar a leitura dos textos',
     'Identificar bichinhos por foto', 'Corrigir falhas e lentidão', 'Não tenho preferência']);
  pergunta('Qual é a chance de você usar o Butterfly GO! na próxima caminhada?',
    ['Com certeza usaria', 'Provavelmente usaria', 'Ainda não sei', 'Provavelmente não usaria', 'Com certeza não usaria']);

  props.setProperty('formularioBeta', form.getEditUrl());
  console.log('Abrir para revisar e publicar — ' + form.getEditUrl());
}

Relatório Final — Aplicativo Meu Transporte

Contexto

Na aula do dia 27/11, ficamos responsáveis pela finalização do projeto. A proposta era concluí-lo utilizando, essencialmente, as informações e os conhecimentos obtidos ao longo do semestre.

O aplicativo

Desenvolvi o aplicativo Meu Transporte, voltado à consulta de saldo e movimentações do Cartão de Transporte Público Estudantil. O app permite acompanhar o saldo, visualizar o cartão, consultar o histórico, realizar recargas simuladas e acessar o suporte.

Estrutura e funcionalidades

A aplicação conta com login por CPF, autenticação com token, tela inicial com saldo e cartão, extrato com filtros por tipo e período, recargas via Pix ou cartão, comprovante com ID copiável, perfil do aluno e canal de suporte com FAQ e chat simulado. O backend local em Node.js funciona como MockServer para testes. Todas as telas seguem o Design System Yellow, definido por mim ao longo da disciplina, com tokens e componentes reutilizáveis que mantêm a consistência visual.

Arquitetura

O projeto foi organizado em MVVM por cena, com separação entre View, Coordinator, ViewModel, Gateway e API/Storage. Também foram adotados Result<T> para tratamento de estado e erros, serviços simulados por trás de interfaces e injeção de dependências em AppDependencies, facilitando a troca entre API e mocks nos testes.

Aprendizados

O semestre trouxe um grande aprendizado na parte de servidor. Na implementação do código, por outro lado, o avanço foi menor, porque a IA foi utilizada na maior parte do desenvolvimento. Ainda assim, o projeto foi importante para compreender como estruturar, modelar e conectar o trabalho diretamente ao backlog.

Apresentação e melhorias

Também elaborei uma apresentação explicativa para stakeholders interessados no projeto. Reconheço que o Meu Transporte ainda tem bastante espaço para melhorias, tanto nas funcionalidades quanto no design, e vejo esse projeto como uma base para evoluções futuras.

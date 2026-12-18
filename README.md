# 🔥 Chama Azul — Salesforce CRM

Sistema de gerenciamento de clientes, pedidos, entregas
e pagamentos para uma distribuidora de gás, desenvolvido
na plataforma Salesforce.

## 🎯 Objetivo

Centralizar e automatizar os processos operacionais
e gerenciais de uma distribuidora de gás, utilizando
recursos declarativos e programáticos do Salesforce.

Projeto desenvolvido para aplicação prática de
conhecimentos em Salesforce Administration e Development.

## 📊 Resultados

| Indicador                                | Resultado    |
| ---------------------------------------- | ------------ |
| Requisitos obrigatórios                  | 12/12        |
| Requisito opcional                       | Implementado |
| Testes Apex aprovados                    | 14/14        |
| Cobertura das classes e trigger testados | 100%         |
| Clientes demonstrativos                  | 30           |
| Pedidos demonstrativos                   | 100          |
| Relatórios gerenciais                    | 4            |
| Dashboard                                | 1            |
| Permission Sets                          | 2            |

Resultados validados em uma Salesforce Developer Edition
em 18/12/2026.

## 📸 Demonstração do sistema

### Painel do Dono

![Painel do Dono](docs/images/painel-do-dono.png)

### Histórico de pedidos do cliente

![Lightning Web Component](docs/images/pedidos-do-cliente.png)

### Gerenciamento de pedidos

![Lista de pedidos](docs/images/lista-de-pedidos.png)

### Testes e cobertura Apex

14 testes aprovados e 100% de cobertura.

![Testes Apex](docs/images/testes-apex.png)

## 🛠️ Tecnologias utilizadas

- Salesforce Lightning Experience
- Salesforce Developer Edition
- Apex
- Apex Triggers
- SOQL
- Lightning Web Components (LWC)
- Salesforce Lightning Flow
- Batch Apex
- Scheduled Apex
- Salesforce Metadata API
- Bulk API 2.0
- Salesforce CLI
- PowerShell
- Visual Studio Code
- Git e GitHub

## 📋 Funcionalidades

### Gerenciamento de clientes

- Cadastro de clientes utilizando o objeto Account.
- Histórico de pedidos por cliente.
- Total de pedidos não cancelados.
- Data do último pedido.
- Controle de saldo de pagamentos fiados.

### Gerenciamento de pedidos

Objeto personalizado `Pedido__c` com:

- Numeração automática.
- Relacionamento com clientes.
- Produto e quantidade.
- Preço unitário e valor total.
- Bairro e taxa de entrega.
- Forma de pagamento.
- Controle de pagamento.
- Status do pedido.
- Data de entrega.
- Entregador responsável.

### Produtos

- P13
- P20
- P45
- Água 20L

### Formas de pagamento

- Dinheiro
- Pix
- Cartão
- Fiado

### Status dos pedidos

- Novo
- Em rota
- Entregue
- Cancelado

## ⚙️ Automações

### Record-Triggered Flow

Cálculo automático da taxa de entrega conforme
o bairro informado no pedido.

| Bairro       |     Taxa |
| ------------ | -------: |
| Nilópolis    |  R$ 0,00 |
| Mesquita     |  R$ 5,00 |
| Belford Roxo |  R$ 8,00 |
| Outro        | R$ 10,00 |

O valor total do pedido é calculado por um campo fórmula:

    Valor total = Quantidade × Preço unitário + Taxa de entrega

### Apex Trigger

O `PedidoTrigger` centraliza os eventos de:

- After Insert
- After Update
- After Delete
- After Undelete

A lógica de negócio é delegada à classe
`PedidoTriggerHandler`.

### Trigger Handler

Responsável por atualizar os indicadores dos clientes:

- Total de pedidos não cancelados.
- Data do último pedido.
- Saldo de pagamentos fiados não quitados.

A implementação utiliza coleções, consultas agregadas
e operações DML em lote.

### Tarefas automáticas de cobrança

Quando um pedido não pago é atualizado para o status
Entregue, o sistema cria uma tarefa de cobrança
com vencimento em três dias.

### Batch Apex e Scheduled Apex

A classe `PedidosAtrasadosBatch` identifica pedidos
com status Novo e data de entrega anterior à data atual.

São criadas tarefas de acompanhamento com prioridade
alta, verificando a existência de tarefas equivalentes
para evitar duplicações em execuções sucessivas.

A classe `PedidosAtrasadosScheduler` dispara o Batch
diariamente às 7h, no horário de Brasília.

Expressão CRON:

    0 0 7 * * ?

## 💻 Lightning Web Component

O componente `pedidosDoCliente` foi desenvolvido
para a página de registro da conta.

Apresenta:

- Total de pedidos.
- Saldo do fiado.
- Últimos dez pedidos.
- Status e informações de pagamento.

O componente utiliza a classe Apex
`PedidosDoClienteController` para consultar os dados.

## 🔐 Segurança e permissões

### Atendente

- Gerenciamento de clientes.
- Criação e edição de pedidos.
- Acesso ao componente Lightning.
- Acesso aos campos necessários para atendimento.

### Entregador

- Consulta de pedidos permitidos.
- Atualização do status.
- Atualização da situação de pagamento.
- Restrições de alteração dos demais campos.

A segurança combina Permission Sets, permissões
de campos, Custom Permission e regra de validação.

O acesso efetivo também depende do perfil do usuário
e das configurações de compartilhamento da organização.

## 📈 Relatórios e Dashboard

O Painel do Dono centraliza quatro indicadores:

1. Vendas por produto no mês.
2. Pedidos por bairro.
3. Saldo do fiado por cliente.
4. Pedidos de hoje por status.

Os indicadores permitem acompanhar a operação,
a distribuição dos pedidos e os pagamentos pendentes.

## 🏗️ Arquitetura

```mermaid
flowchart TD
    A[Salesforce Lightning App] --> B[Account]
    A --> C[Pedido__c]
    C --> D[Regras de validacao]
    C --> E[Record-Triggered Flow]
    C --> F[PedidoTrigger]
    F --> G[PedidoTriggerHandler]
    G --> B
    G --> H[Tarefas de cobranca]
    B --> I[PedidosDoClienteController]
    I --> J[Lightning Web Component]
    B --> K[Relatorios e Dashboard]
    C --> K
    L[Scheduled Apex] --> M[Batch Apex]
    M --> C
    M --> N[Tarefas de acompanhamento]
```

## 📁 Estrutura do projeto

```text
chama-azul-salesforce/
├── force-app/main/default/
│   ├── applications/
│   ├── classes/
│   ├── customPermissions/
│   ├── dashboards/
│   ├── flexipages/
│   ├── flows/
│   ├── layouts/
│   ├── lwc/
│   ├── objects/
│   ├── permissionsets/
│   ├── reports/
│   ├── tabs/
│   └── triggers/
├── data/
│   └── clientes.csv
├── scripts/
│   ├── apex/
│   │   └── agendarPedidosAtrasados.apex
│   └── gerarPedidosDemo.ps1
├── .gitignore
├── README.md
└── sfdx-project.json
```

## 🧪 Testes unitários

Classes de teste:

- `PedidoTriggerHandlerTest`
- `PedidosDoClienteControllerTest`
- `PedidosAtrasadosBatchTest`

Cenários testados:

- Criação de pedidos.
- Pagamento e cancelamento.
- Transferência entre clientes.
- Exclusão e restauração.
- Tarefas de cobrança.
- Prevenção de tarefas duplicadas.
- Processamento em lote de 200 pedidos.
- Consulta de clientes com e sem pedidos.
- Processamento de pedidos atrasados.
- Agendamento do Batch Apex.

### Executar os testes

```powershell
sf apex run test --test-level RunLocalTests --code-coverage --result-format human --wait 10 --target-org ChamaAzul
```

## 🚀 Instalação

### Pré-requisitos

- Salesforce Developer Edition ou ambiente de desenvolvimento.
- Salesforce CLI.
- Git.
- Visual Studio Code.
- PowerShell.

### Autenticar uma organização

```powershell
sf org login web --alias ChamaAzul
```

### Realizar deploy

```powershell
sf project deploy start --source-dir force-app/main/default --target-org ChamaAzul --wait 10
```

Em uma nova organização, revise as configurações
de compartilhamento, usuários, permissões, valores
de país e estado e o usuário de execução do dashboard.

A instalação completa em uma segunda organização
ainda não foi validada.

### Importar clientes demonstrativos

Execute apenas se os clientes demo ainda não existirem:

```powershell
sf data import bulk --sobject Account --file data/clientes.csv --target-org ChamaAzul --line-ending LF --wait 10
```

### Gerar pedidos demonstrativos

```powershell
.\scripts\gerarPedidosDemo.ps1 -Org ChamaAzul
```

### Importar pedidos

```powershell
sf data import bulk --sobject Pedido__c --file data/pedidos.csv --target-org ChamaAzul --line-ending LF --wait 10
```

Não repita a importação após uma carga bem-sucedida.

O CSV de pedidos é gerado utilizando os identificadores
da organização de destino e não é versionado no Git.

### Ativar o agendamento

```powershell
sf apex run --file scripts/apex/agendarPedidosAtrasados.apex --target-org ChamaAzul
```

O usuário responsável pelo agendamento deve estar
configurado com o fuso America/Sao_Paulo.

## 📚 Conhecimentos aplicados

- Salesforce Administration
- Modelagem de dados
- Segurança e controle de acesso
- Automação declarativa
- Programação orientada a objetos
- Desenvolvimento Apex
- Bulkification
- Processamento assíncrono
- Testes unitários
- Desenvolvimento de componentes Lightning
- Gerenciamento de metadados
- Importação de dados
- Controle de versão
- Criação de relatórios e dashboards

## 👨‍💻 Autor

**Caio Ribeiro**

Projeto de portfólio Salesforce Administration
e Salesforce Development.

GitHub: https://github.com/caioronei002-eng

## 📌 Observação

Projeto desenvolvido para fins educacionais
e demonstração de competências técnicas.

Os clientes, pedidos e valores utilizados
são dados fictícios.

## Revisao final

- Atualizacao dos indicadores e pedidos do LWC com refreshApex.
- Cinco testes unitarios Jest aprovados.
- Relatorio Pedidos por bairro renomeado.
- Produto, Bairro e Forma de pagamento obrigatorios.
- Pesquisa habilitada no objeto Pedido.
- Indicadores da Conta somente leitura no layout.
- Codigo Apex formatado com Prettier.
- Deploy validado com testes Apex.

### Executar testes do LWC

    npm ci
    npm run test:unit

No Windows PowerShell, utilize npm.cmd caso npm.ps1 esteja bloqueado.

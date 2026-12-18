@IsTest
private class PedidosAtrasadosBatchTest {

    private static Pedido__c criarPedido(
        Id clienteId,
        String status
    ) {
        return new Pedido__c(
            Cliente__c = clienteId,
            Produto__c = 'P13',
            Quantidade__c = 1,
            Preco_Unitario__c = 110,
            Bairro__c = 'Mesquita',
            Forma_Pagamento__c = 'Pix',
            Pago__c = true,
            Status__c = status,
            Data_Entrega__c = Date.today()
        );
    }

    @IsTest
    static void testarPedidosAtrasados() {

        Account cliente = new Account(
            Name = 'Cliente Teste Batch'
        );
        insert cliente;

        Pedido__c atrasado =
            criarPedido(cliente.Id, 'Novo');

        Pedido__c comEntregador =
            criarPedido(cliente.Id, 'Novo');

        comEntregador.Entregador__c =
            UserInfo.getUserId();

        Pedido__c comTarefa =
            criarPedido(cliente.Id, 'Novo');

        Pedido__c noPrazo =
            criarPedido(cliente.Id, 'Novo');

        Pedido__c entregue =
            criarPedido(cliente.Id, 'Entregue');

        insert new List<Pedido__c>{
            atrasado,
            comEntregador,
            comTarefa,
            noPrazo,
            entregue
        };

        atrasado.Data_Entrega__c =
            Date.today().addDays(-1);

        comEntregador.Data_Entrega__c =
            Date.today().addDays(-1);

        comTarefa.Data_Entrega__c =
            Date.today().addDays(-2);

        entregue.Data_Entrega__c =
            Date.today().addDays(-1);

        update new List<Pedido__c>{
            atrasado,
            comEntregador,
            comTarefa,
            entregue
        };

        insert new Task(
            Subject = 'Acompanhar pedido atrasado',
            WhatId = comTarefa.Id,
            Status = 'Not Started',
            Priority = 'High',
            ActivityDate = Date.today()
        );

        Test.startTest();

        Database.executeBatch(
            new PedidosAtrasadosBatch(),
            200
        );

        Test.stopTest();

        List<Task> tarefas = [
            SELECT Id, WhatId, OwnerId,
                   Priority, ActivityDate
            FROM Task
            WHERE Subject = 'Acompanhar pedido atrasado'
        ];

        System.assertEquals(
            3,
            tarefas.size(),
            'Devem existir exatamente tres tarefas.'
        );

        Set<Id> pedidosComTarefa = new Set<Id>();

        for (Task tarefa : tarefas) {
            pedidosComTarefa.add(tarefa.WhatId);
        }

        System.assert(
            pedidosComTarefa.contains(atrasado.Id)
        );

        System.assert(
            pedidosComTarefa.contains(comEntregador.Id)
        );

        System.assert(
            pedidosComTarefa.contains(comTarefa.Id)
        );

        System.assert(
            !pedidosComTarefa.contains(noPrazo.Id)
        );

        System.assert(
            !pedidosComTarefa.contains(entregue.Id)
        );
    }

    @IsTest
    static void testarAgendamento() {

        String cron = '0 0 7 * * ?';

        Test.startTest();

        String jobId = System.schedule(
            'Teste Pedidos Atrasados',
            cron,
            new PedidosAtrasadosScheduler()
        );

        CronTrigger agendamento = [
            SELECT Id, CronExpression, TimesTriggered
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertEquals(
            cron,
            agendamento.CronExpression
        );

        System.assertEquals(
            0,
            agendamento.TimesTriggered
        );

        Test.stopTest();
    }
}
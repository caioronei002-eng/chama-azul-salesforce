public with sharing class PedidosAtrasadosBatch
    implements Database.Batchable<SObject> {

    private static final String ASSUNTO =
        'Acompanhar pedido atrasado';

    public Database.QueryLocator start(
        Database.BatchableContext bc
    ) {
        return Database.getQueryLocator([
            SELECT Id, Name, OwnerId, Entregador__c,
                   Data_Entrega__c
            FROM Pedido__c
            WHERE Status__c = 'Novo'
            AND Data_Entrega__c < TODAY
        ]);
    }

    public void execute(
        Database.BatchableContext bc,
        List<Pedido__c> pedidos
    ) {
        Set<Id> pedidosIds = new Set<Id>();

        for (Pedido__c pedido : pedidos) {
            pedidosIds.add(pedido.Id);
        }

        Set<Id> pedidosComTarefa = new Set<Id>();

        for (Task tarefa : [
            SELECT WhatId
            FROM Task
            WHERE WhatId IN :pedidosIds
            AND Subject = :ASSUNTO
        ]) {
            pedidosComTarefa.add(tarefa.WhatId);
        }

        List<Task> tarefas = new List<Task>();

        for (Pedido__c pedido : pedidos) {

            if (!pedidosComTarefa.contains(pedido.Id)) {

                tarefas.add(new Task(
                    Subject = ASSUNTO,
                    WhatId = pedido.Id,
                    OwnerId = pedido.Entregador__c != null
                        ? pedido.Entregador__c
                        : pedido.OwnerId,
                    ActivityDate = Date.today(),
                    Status = 'Not Started',
                    Priority = 'High',
                    Description =
                        'Verificar o atraso do pedido '
                        + pedido.Name
                ));
            }
        }

        if (!tarefas.isEmpty()) {
            insert tarefas;
        }
    }

    public void finish(Database.BatchableContext bc) {
    }
}
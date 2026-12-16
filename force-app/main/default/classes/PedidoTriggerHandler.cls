
public with sharing class PedidoTriggerHandler {

    public static void executar(
        System.TriggerOperation operacao,
        List<Pedido__c> novosPedidos,
        Map<Id, Pedido__c> pedidosAnteriores
    ) {
        Set<Id> clientesAfetados = new Set<Id>();

        if (novosPedidos != null) {
            for (Pedido__c pedido : novosPedidos) {
                if (pedido.Cliente__c != null) {
                    clientesAfetados.add(pedido.Cliente__c);
                }
            }
        }

        if (pedidosAnteriores != null) {
            for (Pedido__c pedido : pedidosAnteriores.values()) {
                if (pedido.Cliente__c != null) {
                    clientesAfetados.add(pedido.Cliente__c);
                }
            }
        }

        recalcularClientes(clientesAfetados);

        // R7 - Criar tarefas de cobranca.
    }

    private static void recalcularClientes(Set<Id> clientesAfetados) {

        if (clientesAfetados.isEmpty()) {
            return;
        }

        Map<Id, Account> contas = new Map<Id, Account>();

        for (Id clienteId : clientesAfetados) {
            contas.put(clienteId, new Account(
                Id = clienteId,
                Total_Pedidos__c = 0,
                Ultimo_Pedido__c = null,
                Saldo_Fiado__c = 0
            ));
        }

        // Total de pedidos nao cancelados.
        List<AggregateResult> totais = [
            SELECT Cliente__c, COUNT(Id) quantidade
            FROM Pedido__c
            WHERE Cliente__c IN :clientesAfetados
            AND (Status__c != 'Cancelado' OR Status__c = null)
            GROUP BY Cliente__c
        ];

        for (AggregateResult resultado : totais) {
            Id clienteId = (Id) resultado.get('Cliente__c');

            contas.get(clienteId).Total_Pedidos__c =
                (Integer) resultado.get('quantidade');
        }

        // Data de criacao do pedido mais recente.
        List<AggregateResult> ultimosPedidos = [
            SELECT Cliente__c, MAX(CreatedDate) ultimaData
            FROM Pedido__c
            WHERE Cliente__c IN :clientesAfetados
            GROUP BY Cliente__c
        ];

        for (AggregateResult resultado : ultimosPedidos) {
            Id clienteId = (Id) resultado.get('Cliente__c');

            Datetime ultimaData =
                (Datetime) resultado.get('ultimaData');

            contas.get(clienteId).Ultimo_Pedido__c =
                ultimaData.date();
        }

        // Saldo de pedidos fiados em aberto.
        List<AggregateResult> saldos = [
            SELECT Cliente__c, SUM(Valor_Total__c) saldo
            FROM Pedido__c
            WHERE Cliente__c IN :clientesAfetados
            AND Forma_Pagamento__c = 'Fiado'
            AND Pago__c = false
            AND (Status__c != 'Cancelado' OR Status__c = null)
            GROUP BY Cliente__c
        ];

        for (AggregateResult resultado : saldos) {
            Id clienteId = (Id) resultado.get('Cliente__c');

            contas.get(clienteId).Saldo_Fiado__c =
                (Decimal) resultado.get('saldo');
        }

        update contas.values();
    }
}

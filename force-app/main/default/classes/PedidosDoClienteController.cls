public with sharing class PedidosDoClienteController {

    @AuraEnabled(cacheable=true)
    public static Account buscarIndicadores(Id recordId) {

        if (recordId == null) {
            return null;
        }

        return [
            SELECT Id, Total_Pedidos__c, Saldo_Fiado__c
            FROM Account
            WHERE Id = :recordId
            WITH USER_MODE
            LIMIT 1
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Pedido__c> buscarPedidos(Id recordId) {

        if (recordId == null) {
            return new List<Pedido__c>();
        }

        return [
            SELECT Id, Name, Produto__c,
                   Quantidade__c, Valor_Total__c,
                   Status__c, Pago__c
            FROM Pedido__c
            WHERE Cliente__c = :recordId
            WITH USER_MODE
            ORDER BY CreatedDate DESC, Id DESC
            LIMIT 10
        ];
    }
}
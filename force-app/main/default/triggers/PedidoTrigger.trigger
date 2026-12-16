trigger PedidoTrigger on Pedido__c (
    after insert,
    after update,
    after delete,
    after undelete
) {
    PedidoTriggerHandler.executar(
        Trigger.operationType,
        Trigger.new,
        Trigger.oldMap
    );
}
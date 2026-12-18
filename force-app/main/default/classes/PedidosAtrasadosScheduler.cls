public with sharing class PedidosAtrasadosScheduler
    implements Schedulable {

    public void execute(SchedulableContext sc) {
        Database.executeBatch(
            new PedidosAtrasadosBatch(),
            200
        );
    }
}
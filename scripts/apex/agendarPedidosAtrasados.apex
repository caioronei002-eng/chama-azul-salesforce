String nomeJob = 'Chama Azul - Pedidos Atrasados';
String cron = '0 0 7 * * ?';

System.assertEquals(
    'America/Sao_Paulo',
    UserInfo.getTimeZone().getID(),
    'Configure o fuso horario do usuario para America/Sao_Paulo.'
);

List<CronTrigger> existentes = [
    SELECT Id, State
    FROM CronTrigger
    WHERE CronJobDetail.Name = :nomeJob
    AND State NOT IN ('DELETED', 'COMPLETE', 'ERROR')
];

if (existentes.isEmpty()) {
    String jobId = System.schedule(
        nomeJob,
        cron,
        new PedidosAtrasadosScheduler()
    );

    System.debug('Agendamento criado: ' + jobId);
} else {
    System.debug('O agendamento ja existe.');
}

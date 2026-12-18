
@IsTest
private class PedidoTriggerHandlerTest {

    @TestSetup
    static void prepararDados() {

        insert new List<Account>{
            new Account(Name = 'Cliente Teste A'),
            new Account(Name = 'Cliente Teste B')
        };
    }

    private static Account buscarCliente(String nome) {

        return [
            SELECT Id, Name, Total_Pedidos__c,
                   Ultimo_Pedido__c, Saldo_Fiado__c
            FROM Account
            WHERE Name = :nome
            LIMIT 1
        ];
    }

    private static Pedido__c criarPedido(Id clienteId) {

        return new Pedido__c(
            Cliente__c = clienteId,
            Produto__c = 'P13',
            Quantidade__c = 2,
            Preco_Unitario__c = 110,
            Bairro__c = 'Mesquita',
            Forma_Pagamento__c = 'Fiado',
            Pago__c = false,
            Status__c = 'Novo',
            Data_Entrega__c = Date.today()
        );
    }

    @IsTest
    static void testarCriacaoPedido() {

        Account cliente = buscarCliente('Cliente Teste A');

        Pedido__c pedido = criarPedido(cliente.Id);

        Test.startTest();

        insert pedido;

        Test.stopTest();

        cliente = buscarCliente('Cliente Teste A');

        System.assertEquals(
            1,
            cliente.Total_Pedidos__c,
            'O cliente deve possuir um pedido.'
        );

        System.assertEquals(
            Date.today(),
            cliente.Ultimo_Pedido__c,
            'A data do ultimo pedido deve ser hoje.'
        );

        System.assertEquals(
            225,
            cliente.Saldo_Fiado__c,
            'O saldo fiado deve incluir a taxa de entrega.'
        );
    }

    @IsTest
    static void testarPagamentoECancelamento() {

        Account cliente = buscarCliente('Cliente Teste A');
        Pedido__c pedido = criarPedido(cliente.Id);
        insert pedido;

        Test.startTest();

        // Confirmar pagamento.
        pedido.Pago__c = true;
        update pedido;

        cliente = buscarCliente('Cliente Teste A');

        System.assertEquals(1, cliente.Total_Pedidos__c);
        System.assertEquals(0, cliente.Saldo_Fiado__c);

        // Reabrir pagamento.
        pedido.Pago__c = false;
        update pedido;

        cliente = buscarCliente('Cliente Teste A');

        System.assertEquals(225, cliente.Saldo_Fiado__c);

        // Cancelar pedido.
        pedido.Status__c = 'Cancelado';
        update pedido;

        cliente = buscarCliente('Cliente Teste A');

        System.assertEquals(0, cliente.Total_Pedidos__c);
        System.assertEquals(0, cliente.Saldo_Fiado__c);

        // Reativar pedido.
        pedido.Status__c = 'Novo';
        update pedido;

        Test.stopTest();

        cliente = buscarCliente('Cliente Teste A');

        System.assertEquals(1, cliente.Total_Pedidos__c);
        System.assertEquals(225, cliente.Saldo_Fiado__c);
    }

    @IsTest
    static void testarTransferenciaExclusaoERestauracao() {

        Account clienteA = buscarCliente('Cliente Teste A');
        Account clienteB = buscarCliente('Cliente Teste B');

        Pedido__c pedido = criarPedido(clienteA.Id);
        insert pedido;

        Test.startTest();

        // Transferir o pedido.
        pedido.Cliente__c = clienteB.Id;
        update pedido;

        clienteA = buscarCliente('Cliente Teste A');
        clienteB = buscarCliente('Cliente Teste B');

        System.assertEquals(0, clienteA.Total_Pedidos__c);
        System.assertEquals(0, clienteA.Saldo_Fiado__c);
        System.assertEquals(null, clienteA.Ultimo_Pedido__c);

        System.assertEquals(1, clienteB.Total_Pedidos__c);
        System.assertEquals(225, clienteB.Saldo_Fiado__c);

        // Excluir pedido.
        delete pedido;

        clienteB = buscarCliente('Cliente Teste B');

        System.assertEquals(0, clienteB.Total_Pedidos__c);
        System.assertEquals(0, clienteB.Saldo_Fiado__c);
        System.assertEquals(null, clienteB.Ultimo_Pedido__c);

        // Restaurar pedido.
        undelete pedido;

        Test.stopTest();

        clienteB = buscarCliente('Cliente Teste B');

        System.assertEquals(1, clienteB.Total_Pedidos__c);
        System.assertEquals(225, clienteB.Saldo_Fiado__c);
        System.assertEquals(Date.today(), clienteB.Ultimo_Pedido__c);
    }

    @IsTest
    static void testarPedidoSemCliente() {

        Pedido__c pedido = criarPedido(null);
        pedido.Forma_Pagamento__c = 'Pix';

        Test.startTest();

        insert pedido;

        Test.stopTest();

        System.assertNotEquals(null, pedido.Id);
    }

    @IsTest
    static void testarCobrancaSemDuplicidade() {

        Account cliente = buscarCliente('Cliente Teste A');

        Pedido__c pedido = criarPedido(cliente.Id);
        insert pedido;

        Pedido__c pedidoGravado = [
            SELECT Name, OwnerId
            FROM Pedido__c
            WHERE Id = :pedido.Id
        ];

        Test.startTest();

        pedido.Status__c = 'Entregue';
        update pedido;

        List<Task> tarefas = [
            SELECT Subject, ActivityDate, OwnerId, WhatId
            FROM Task
            WHERE WhatId = :pedido.Id
        ];

        System.assertEquals(1, tarefas.size());

        System.assertEquals(
            'Cobrar pagamento do pedido ' + pedidoGravado.Name,
            tarefas[0].Subject
        );

        System.assertEquals(
            Date.today().addDays(3),
            tarefas[0].ActivityDate
        );

        System.assertEquals(
            pedidoGravado.OwnerId,
            tarefas[0].OwnerId
        );

        // Editar sem alterar o status.
        pedido.Data_Entrega__c = Date.today().addDays(1);
        update pedido;

        Test.stopTest();

        Integer quantidadeTarefas = [
            SELECT COUNT()
            FROM Task
            WHERE WhatId = :pedido.Id
        ];

        System.assertEquals(1, quantidadeTarefas);
    }

    @IsTest
    static void testarPedidoPagoSemCobranca() {

        Account cliente = buscarCliente('Cliente Teste A');
        Pedido__c pedido = criarPedido(cliente.Id);

        pedido.Pago__c = true;
        insert pedido;

        Test.startTest();

        pedido.Status__c = 'Entregue';
        update pedido;

        Test.stopTest();

        Integer quantidadeTarefas = [
            SELECT COUNT()
            FROM Task
            WHERE WhatId = :pedido.Id
        ];

        System.assertEquals(0, quantidadeTarefas);
    }

    @IsTest
    static void testarBulkificacao200Pedidos() {

        Account clienteA = buscarCliente('Cliente Teste A');
        Account clienteB = buscarCliente('Cliente Teste B');

        List<Pedido__c> pedidos = new List<Pedido__c>();

        for (Integer i = 0; i < 200; i++) {

            Id clienteId = i < 100
                ? clienteA.Id
                : clienteB.Id;

            Pedido__c pedido = criarPedido(clienteId);

            pedidos.add(pedido);
        }

        Test.startTest();

        insert pedidos;

        for (Pedido__c pedido : pedidos) {
            pedido.Status__c = 'Entregue';
        }

        update pedidos;

        Test.stopTest();

        clienteA = buscarCliente('Cliente Teste A');
        clienteB = buscarCliente('Cliente Teste B');

        System.assertEquals(100, clienteA.Total_Pedidos__c);
        System.assertEquals(100, clienteB.Total_Pedidos__c);

        System.assertEquals(22500, clienteA.Saldo_Fiado__c);
        System.assertEquals(22500, clienteB.Saldo_Fiado__c);

        Set<Id> pedidosIds =
            new Map<Id, Pedido__c>(pedidos).keySet();

        Integer quantidadeTarefas = [
            SELECT COUNT()
            FROM Task
            WHERE WhatId IN :pedidosIds
        ];

        System.assertEquals(200, quantidadeTarefas);
    }

    @IsTest
    static void testarCobrancaComEntregador() {

        User entregador = new User(
            FirstName = 'Usuario',
            LastName = 'Entregador Teste',
            Alias = 'entrega',
            Email = 'entregador@example.com',
            Username = 'entregador.' +
                UserInfo.getOrganizationId() + '.' +
                System.now().getTime() + '@example.com',
            ProfileId = UserInfo.getProfileId(),
            TimeZoneSidKey = 'America/Sao_Paulo',
            LocaleSidKey = 'pt_BR',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'pt_BR'
        );

        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert entregador;
        }

        Account cliente = buscarCliente('Cliente Teste A');

        Pedido__c pedido = criarPedido(cliente.Id);
        pedido.Entregador__c = entregador.Id;

        insert pedido;

        Test.startTest();

        pedido.Status__c = 'Entregue';
        update pedido;

        Test.stopTest();

        Task tarefa = [
            SELECT OwnerId, WhatId
            FROM Task
            WHERE WhatId = :pedido.Id
            LIMIT 1
        ];

        System.assertEquals(
            entregador.Id,
            tarefa.OwnerId,
            'A cobranca deve ser atribuida ao entregador.'
        );
    }
}

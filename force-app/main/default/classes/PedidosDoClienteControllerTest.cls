@IsTest
private class PedidosDoClienteControllerTest {

    @IsTest
    static void testarClienteComPedidos() {

        Account cliente = new Account(
            Name = 'Cliente Teste LWC'
        );

        Account outroCliente = new Account(
            Name = 'Outro Cliente'
        );

        insert new List<Account>{cliente, outroCliente};

        List<Pedido__c> pedidos = new List<Pedido__c>();

        for (Integer i = 0; i < 11; i++) {
            pedidos.add(new Pedido__c(
                Cliente__c = cliente.Id,
                Produto__c = 'P13',
                Quantidade__c = 2,
                Preco_Unitario__c = 110,
                Bairro__c = 'Mesquita',
                Forma_Pagamento__c = 'Fiado',
                Pago__c = false,
                Status__c = 'Novo',
                Data_Entrega__c = Date.today()
            ));
        }

        insert pedidos;

        for (Integer i = 0; i < pedidos.size(); i++) {
            Test.setCreatedDate(
                pedidos[i].Id,
                Datetime.now().addDays(-i)
            );
        }

        insert new Pedido__c(
            Cliente__c = outroCliente.Id,
            Produto__c = 'P13',
            Quantidade__c = 1,
            Preco_Unitario__c = 110,
            Bairro__c = 'Mesquita',
            Forma_Pagamento__c = 'Pix',
            Pago__c = true,
            Status__c = 'Novo',
            Data_Entrega__c = Date.today()
        );

        Test.startTest();

        Account indicadores =
            PedidosDoClienteController.buscarIndicadores(cliente.Id);

        List<Pedido__c> resultado =
            PedidosDoClienteController.buscarPedidos(cliente.Id);

        Test.stopTest();

        System.assertEquals(11, indicadores.Total_Pedidos__c);
        System.assertEquals(2475, indicadores.Saldo_Fiado__c);
        System.assertEquals(10, resultado.size());

        for (Integer i = 0; i < resultado.size(); i++) {
            System.assertEquals(pedidos[i].Id, resultado[i].Id);
        }
    }

    @IsTest
    static void testarClienteSemPedidos() {

        Account cliente = new Account(
            Name = 'Cliente Sem Pedidos'
        );

        insert cliente;

        Test.startTest();

        Account indicadores =
            PedidosDoClienteController.buscarIndicadores(cliente.Id);

        List<Pedido__c> resultado =
            PedidosDoClienteController.buscarPedidos(cliente.Id);

        Test.stopTest();

        System.assertEquals(cliente.Id, indicadores.Id);
        System.assertEquals(0, resultado.size());
    }

    @IsTest
    static void testarIdNulo() {

        Test.startTest();

        System.assertEquals(
            null,
            PedidosDoClienteController.buscarIndicadores(null)
        );

        System.assertEquals(
            0,
            PedidosDoClienteController.buscarPedidos(null).size()
        );

        Test.stopTest();
    }
}
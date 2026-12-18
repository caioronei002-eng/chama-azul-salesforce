import { LightningElement, api, wire } from 'lwc';

import buscarIndicadores from '@salesforce/apex/PedidosDoClienteController.buscarIndicadores';
import buscarPedidos from '@salesforce/apex/PedidosDoClienteController.buscarPedidos';

const COLUNAS = [
    { label: 'Pedido', fieldName: 'Name' },
    { label: 'Produto', fieldName: 'Produto__c' },
    {
        label: 'Quantidade',
        fieldName: 'Quantidade__c',
        type: 'number'
    },
    {
        label: 'Valor total',
        fieldName: 'Valor_Total__c',
        type: 'currency',
        typeAttributes: { currencyCode: 'BRL' }
    },
    { label: 'Status', fieldName: 'Status__c' },
    {
        label: 'Pago',
        fieldName: 'Pago__c',
        type: 'boolean'
    }
];

export default class PedidosDoCliente extends LightningElement {

    @api recordId;

    colunas = COLUNAS;

    @wire(buscarIndicadores, { recordId: '$recordId' })
    indicadores;

    @wire(buscarPedidos, { recordId: '$recordId' })
    pedidos;

    get totalPedidos() {
        return this.indicadores?.data?.Total_Pedidos__c ?? 0;
    }

    get saldoFiado() {
        return this.indicadores?.data?.Saldo_Fiado__c ?? 0;
    }

    get listaPedidos() {
        return this.pedidos?.data ?? [];
    }

    get possuiPedidos() {
        return this.listaPedidos.length > 0;
    }

    get possuiErro() {
        return Boolean(
            this.indicadores?.error || this.pedidos?.error
        );
    }

    get carregando() {
        return !this.possuiErro &&
            (this.indicadores?.data === undefined ||
             this.pedidos?.data === undefined);
    }
}
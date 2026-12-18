import { createElement } from "lwc";
import PedidosDoCliente from "c/pedidosDoCliente";

import buscarIndicadores from "@salesforce/apex/PedidosDoClienteController.buscarIndicadores";
import buscarPedidos from "@salesforce/apex/PedidosDoClienteController.buscarPedidos";
import { refreshApex } from "@salesforce/apex";

jest.mock(
  "@salesforce/apex/PedidosDoClienteController.buscarIndicadores",
  () => {
    const { createApexTestWireAdapter } = require("@salesforce/sfdx-lwc-jest");

    return {
      default: createApexTestWireAdapter(jest.fn())
    };
  },
  { virtual: true }
);

jest.mock(
  "@salesforce/apex/PedidosDoClienteController.buscarPedidos",
  () => {
    const { createApexTestWireAdapter } = require("@salesforce/sfdx-lwc-jest");

    return {
      default: createApexTestWireAdapter(jest.fn())
    };
  },
  { virtual: true }
);

jest.mock(
  "@salesforce/apex",
  () => ({
    refreshApex: jest.fn()
  }),
  { virtual: true }
);

const INDICADORES = {
  Total_Pedidos__c: 1,
  Saldo_Fiado__c: 225
};

const PEDIDOS = [
  {
    Id: "a01000000000001AAA",
    Name: "PED-0001",
    Produto__c: "P13",
    Quantidade__c: 2,
    Valor_Total__c: 225,
    Status__c: "Entregue",
    Pago__c: false
  }
];

function criarComponente() {
  const element = createElement("c-pedidos-do-cliente", {
    is: PedidosDoCliente
  });

  element.recordId = "001000000000001AAA";

  document.body.appendChild(element);

  return element;
}

async function aguardarRenderizacao() {
  await Promise.resolve();
  await Promise.resolve();
  await Promise.resolve();
  await Promise.resolve();
  await Promise.resolve();
}

describe("c-pedidos-do-cliente", () => {
  beforeEach(() => {
    refreshApex.mockResolvedValue(undefined);
  });

  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }

    jest.resetAllMocks();
  });

  it("exibe os indicadores e os pedidos do cliente", async () => {
    const element = criarComponente();

    buscarIndicadores.emit(INDICADORES);
    buscarPedidos.emit(PEDIDOS);

    await aguardarRenderizacao();

    const tabela = element.shadowRoot.querySelector("lightning-datatable");

    const saldo = element.shadowRoot.querySelector(
      "lightning-formatted-number"
    );

    expect(tabela.data).toEqual(PEDIDOS);
    expect(saldo.value).toBe(225);
  });

  it("exibe mensagem quando o cliente nao possui pedidos", async () => {
    const element = criarComponente();

    buscarIndicadores.emit({
      Total_Pedidos__c: 0,
      Saldo_Fiado__c: 0
    });

    buscarPedidos.emit([]);

    await aguardarRenderizacao();

    expect(element.shadowRoot.textContent).toContain(
      "Nenhum pedido encontrado para este cliente."
    );

    expect(element.shadowRoot.querySelector("lightning-datatable")).toBeNull();
  });

  it("exibe mensagem quando ocorre erro na consulta", async () => {
    const element = criarComponente();

    buscarIndicadores.error();
    buscarPedidos.emit([]);

    await aguardarRenderizacao();

    expect(element.shadowRoot.textContent).toContain(
      "Não foi possível carregar os pedidos do cliente."
    );
  });

  it("atualiza indicadores e pedidos ao clicar no botao", async () => {
    const element = criarComponente();

    buscarIndicadores.emit(INDICADORES);
    buscarPedidos.emit(PEDIDOS);

    await aguardarRenderizacao();

    const botao = element.shadowRoot.querySelector("lightning-button");

    botao.click();

    await aguardarRenderizacao();

    expect(refreshApex).toHaveBeenCalledTimes(2);

    expect(refreshApex).toHaveBeenCalledWith(
      expect.objectContaining({ data: INDICADORES })
    );

    expect(refreshApex).toHaveBeenCalledWith(
      expect.objectContaining({ data: PEDIDOS })
    );
  });

  it("exibe mensagem quando a atualizacao falha", async () => {
    const element = criarComponente();

    buscarIndicadores.emit(INDICADORES);
    buscarPedidos.emit(PEDIDOS);

    refreshApex.mockRejectedValue(new Error("Falha na atualização"));

    await aguardarRenderizacao();

    element.shadowRoot.querySelector("lightning-button").click();

    await aguardarRenderizacao();

    expect(element.shadowRoot.textContent).toContain(
      "Não foi possível atualizar os dados. Tente novamente."
    );
  });
});

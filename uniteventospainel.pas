unit unitEventosPainel;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, unitPedidoConta ;
  type
    TAddItemDisplay = procedure(Painel : TObject) of object;
    TTimerCabecalhoPedidoConta = procedure(obj : TObject) of object;
    TChangePedidoConta = procedure(obj : TObject) of object;
    TEnviarMensagem = procedure(txt : string) of object;
    TPedidoContaClick = procedure(PedidoConta : TPedidoConta) of object;
    TPainelSetorChange = procedure(PedidoConta : TPedidoConta) of object;
    TPainelPaginacao = procedure(pagina : integer ; item, max : integer) of object;

implementation

end.


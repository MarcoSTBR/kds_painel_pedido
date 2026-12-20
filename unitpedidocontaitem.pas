unit unitPedidoContaItem;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson;
 type

   { TPedidoContaItem }

   TPedidoContaItem = class
    private
     FID                    : integer ;
     FCONTA_PEDIDO_PAINEL_ID: integer ;
     FQUANTIDADE            : double ;
     FPRODUTO               : string ;
     FOBS                   : string ;
     FSTATUS                : INTEGER;
   public
     Constructor Create(J :TJSONData) ;
   published
     property ID         : integer read FID write FID ;
     property CONTA_PEDIDO_PAINEL_ID : integer read FCONTA_PEDIDO_PAINEL_ID write FCONTA_PEDIDO_PAINEL_ID ;
     property QUANTIDADE : double read FQUANTIDADE write FQUANTIDADE ;
     property PRODUTO    : string read FPRODUTO write FPRODUTO ;
     property OBS        : string read FOBS write FOBS ;
     property STATUS     : integer read FSTATUS write FSTATUS ;

   end;

implementation

{ TPedidoContaItem }

constructor TPedidoContaItem.Create(J: TJSONData);
begin
  inherited Create;
  FID                    := J.FindPath('ID').AsInteger ;
  FCONTA_PEDIDO_PAINEL_ID:= J.FindPath('CONTA_PEDIDO_PAINEL_ID').AsInteger ;
  FQUANTIDADE            := J.FindPath('QUANTIDADE').AsFloat ;
  FPRODUTO               := J.FindPath('PRODUTO').AsString ;
  FOBS                   := J.FindPath('OBS').AsString ;    ;
  FSTATUS                := J.FindPath('STATUS').AsInteger ;
end;

end.


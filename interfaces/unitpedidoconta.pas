unit unitPedidoConta;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson ;
  type

    { TPedidoConta }

    TPedidoConta = class
     private
//      FClick            : TNotifyEvent ;

      FID               : integer ;
      FSETOR_PAINEL_ID  : integer ;
      FPEDIDO           : string ;
      FGARCON           : string ;
      FDATA             : TDateTime ;
      FSTATUS           : integer ;
      FDATA_BAIXA       : TDateTime ;
      FITENS            : TStringList ;
      function StringToDataTime(dt: string): TDateTime;
     protected
     public
      procedure Click(Sender: TObject);
      Constructor Create(J : TJSONData) ;
      destructor Destroy; override;
      function getJSON_BAIXA : TJSONData;
     published
      property ID               : integer read FID write FID ;
      property SETOR_PAINEL_ID  : integer read FSETOR_PAINEL_ID write FSETOR_PAINEL_ID ;
      property PEDIDO           : string read FPEDIDO write FPEDIDO ;
      property GARCON           : string read FGARCON write FGARCON ;
      property DATA             : TDateTime read FDATA write FDATA ;
      property STATUS           : integer read FSTATUS write FSTATUS ;
      property DATA_BAIXA       : TDateTime read FDATA_BAIXA write FDATA_BAIXA ;
      property ITENS            : TStringList read FITENS write FITENS ;
//      property onClick          : TNotifyEvent read FClick write FClick ;
     end;

implementation

{ TPedidoConta }

function TPedidoConta.StringToDataTime(dt: string): TDateTime;
VAR d :string ;
begin
     d := copy(dt, 9, 2) +'/'+ copy(dt, 6, 2)+'/'+ copy(dt, 1, 4)+ ' '+copy(dt, 12, 8) ;
     Result := StrToDateTime(d) ;
end;

procedure TPedidoConta.Click(Sender: TObject);
begin
    Sender := self ;
end;

constructor TPedidoConta.Create(J: TJSONData);
begin
  inherited Create ;
  FID                  := J.FindPath('ID').AsInteger ;
  FSETOR_PAINEL_ID     := J.FindPath('SETOR_PAINEL_ID').AsInteger ;
  FPEDIDO              := J.FindPath('PEDIDO').AsString ;
  FGARCON              := J.FindPath('GARCON').AsString ;
  FDATA                := StringToDataTime(J.FindPath('DATA').AsString) ;
  FSTATUS              := J.FindPath('STATUS').AsInteger ;
  FITENS               := TStringList.Create ;
  FITENS.OwnsObjects   := True ;   // libera os TPedidoContaItem junto com o pedido
end;

destructor TPedidoConta.Destroy;
begin
  FITENS.Free;
  inherited Destroy;
end;

function TPedidoConta.getJSON_BAIXA: TJSONData;
var j : TJSONObject ;
begin
  j := TJSONObject.Create ;
  j.Add('STATUS', 0);
  j.Add('DATA_BAIXA', FormatDateTime('YYYY-MM-DD HH:NN:SS', now));
  result := j ;
end;

end.


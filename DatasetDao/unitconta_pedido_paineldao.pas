unit unitConta_Pedido_PainelDao;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, unitDao;
  type

    { TConta_Pedido_PainelDao }

    TConta_Pedido_PainelDao = class(TDao)
     function getTabela : string ; override ;
     function getIndex : string ; override ;
     function getTipoIndex : TypeIndex ; override ;
     function getQueryName : string ; override ;
     Constructor Create ;
    end;

//var Conta_Pedido_PainelDao : TConta_Pedido_PainelDao ;


implementation
USes DB ;

{ TConta_Pedido_PainelDao }

function TConta_Pedido_PainelDao.getTabela: string;
begin
   result := 'CONTA_PEDIDO_PAINEL' ;
end;

function TConta_Pedido_PainelDao.getIndex: string;
begin
  result := 'id' ;
end;

function TConta_Pedido_PainelDao.getTipoIndex: TypeIndex;
begin
    result := t_max;
end;

function TConta_Pedido_PainelDao.getQueryName: string;
begin
    result := 'ZQContaPedido_Painel' ;
end;

constructor TConta_Pedido_PainelDao.Create;
begin
  inherited ;
  addCampos('ID', ftInteger, 11, true, false) ;
  addCampos('SETOR_PAINEL_ID', ftInteger, 100, false, false) ;
  addCampos('PEDIDO', ftString, 100, false, false) ;
  addCampos('GARCON', ftString, 100, false, false) ;
  addCampos('DATA', ftTimeStamp, 11, false, false) ;
  addCampos('STATUS', ftInteger, 11, false, false) ;
  addCampos('DATA_BAIXA', ftTimeStamp, 11, false, false) ;
end;

{
initialization
  Conta_Pedido_PainelDao := TConta_Pedido_PainelDao.Create ;

finalization
  Conta_Pedido_PainelDao.Free;
}
end.


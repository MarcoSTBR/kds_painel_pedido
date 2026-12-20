unit unitConta_Pedido_Painel_ItemDao;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, unitDao;
  type

   { TConta_Pedido_Painel_ItemDao }

   TConta_Pedido_Painel_ItemDao = class(TDao)
     function getTabela : string ; override ;
     function getIndex : string ; override ;
     function getTipoIndex : TypeIndex ; override ;
     function getQueryName : string ; override ;
     Constructor Create ;
    end;

//var     Conta_Pedido_Painel_ItemDao : TConta_Pedido_Painel_ItemDao ;

implementation
uses db ;

{ TConta_Pedido_Painel_ItemDao }

function TConta_Pedido_Painel_ItemDao.getTabela: string;
begin
  result := 'CONTA_PEDIDO_PAINEL_ITEM' ;
end;

function TConta_Pedido_Painel_ItemDao.getIndex: string;
begin
   result := 'ID' ;
end;

function TConta_Pedido_Painel_ItemDao.getTipoIndex: TypeIndex;
begin
   result := t_max;
end;

function TConta_Pedido_Painel_ItemDao.getQueryName: string;
begin
   result := 'ZQContaPedido_Painel_Item' ;
end;

constructor TConta_Pedido_Painel_ItemDao.Create;
begin
  inherited ;
  addCampos('ID', ftInteger, 11, true, false) ;
  addCampos('CONTA_PEDIDO_PAINEL_ID', ftInteger, 100, false, false) ;
  addCampos('QUANTIDADE', ftFloat, 100, false, false) ;
  addCampos('PRODUTO', ftInteger, 100, false, false) ;
  addCampos('OBS', ftMemo, 11, false, false) ;
  addCampos('STATUS', ftInteger, 11, false, false) ;
end;

{
initialization
   Conta_Pedido_Painel_ItemDao := TConta_Pedido_Painel_ItemDao.Create ;
finalization
   Conta_Pedido_Painel_ItemDao.Free;
}
end.


unit unitSetor_Painel_GrupoDao;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, unitDao;
  type

    { TSetor_Painel_GrupoDao }

    TSetor_Painel_GrupoDao = class(TDao)
     function getTabela : string ; override ;
     function getIndex : string ; override ;
     function getTipoIndex : TypeIndex ; override ;
     function getQueryName : string ; override ;
     Constructor Create ;
   end;

//var   Setor_Painel_GrupoDao : TSetor_Painel_GrupoDao ;

implementation
USes DB ;

{ TSetor_Painel_GrupoDao }

function TSetor_Painel_GrupoDao.getTabela: string;
begin
  result := 'SETOR_PAINEL_GRUPO' ;
end;

function TSetor_Painel_GrupoDao.getIndex: string;
begin
  result := 'ID' ;
end;

function TSetor_Painel_GrupoDao.getTipoIndex: TypeIndex;
begin
  result := t_max;
end;

function TSetor_Painel_GrupoDao.getQueryName: string;
begin
  result := 'ZQSetor_Painel_Grupo'
end;

constructor TSetor_Painel_GrupoDao.Create;
begin
  inherited ;
  addCampos('ID', ftInteger, 11, true, false) ;
  addCampos('SETOR_PAINEL_ID', ftInteger, 100, false, false) ;
  addCampos('CONF_TERMINAL_ID', ftInteger, 100, false, false) ;
  addCampos('SETOR_ID', ftInteger, 250, false, false) ;
end;

{
initialization
  Setor_Painel_GrupoDao := TSetor_Painel_GrupoDao.Create ;

finalization
  Setor_Painel_GrupoDao.Free;
}
end.


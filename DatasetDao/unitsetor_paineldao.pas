unit unitSetor_PainelDao;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, unitDao;
 type

   { TSetor_PainelDao }

   TSetor_PainelDao = class(TDao)
     function getTabela : string ; override ;
     function getIndex : string ; override ;
     function getTipoIndex : TypeIndex ; override ;
     function getQueryName : string ; override ;
    end;

var
    Setor_PainelDao : TSetor_PainelDao ;
implementation

{ TSetor_PainelDao }

function TSetor_PainelDao.getTabela: string;
begin
  result := 'SETOR_PAINEL' ;
end;

function TSetor_PainelDao.getIndex: string;
begin
    result := 'id' ;
end;

function TSetor_PainelDao.getTipoIndex: TypeIndex;
begin
    result := t_max;
end;

function TSetor_PainelDao.getQueryName: string;
begin
   result := 'ZQSetor_PainelDao' ;
end;

initialization
 Setor_PainelDao := TSetor_PainelDao.Create ;

finalization
 Setor_PainelDao.Free;

end.


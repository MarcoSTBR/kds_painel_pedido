unit unitConfTerminalDao;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, unitDao;
  type

   { TConfTerminalDao }

   TConfTerminalDao = class(TDao)
     function getTabela : string ; override ;
     function getIndex : string ; override ;
     function getTipoIndex : TypeIndex ; override ;
     function getQueryName : string ; override ;
    end;

//var   ConfTerminalDao : TConfTerminalDao ;

implementation

{ TConfTerminalDao }

function TConfTerminalDao.getTabela: string;
begin
      result := 'CONF_TERMINAL' ;

end;

function TConfTerminalDao.getIndex: string;
begin
       result := 'id' ;
end;

function TConfTerminalDao.getTipoIndex: TypeIndex;
begin
      result := t_max;
end;

function TConfTerminalDao.getQueryName: string;
begin
      result := 'ZQConfTerminalDao' ;
end;
{
initialization
  ConfTerminalDao := TConfTerminalDao.Create ;
finalization
  ConfTerminalDao.Free ;
}
end.


unit unitIdao;

{$mode delphi}

interface

uses
  Classes, SysUtils, fpjson;
  Type
    { IDao }
    IDao = interface
      function getTabela : string ;
      function getIndex : string ;
      function Consultar(filter : TJSONData ; order : string) : TJSONArray ;
      function incluir(data : TJSONData) : TJSONData ;
      function alterar(id : string ; data : TJSONData) : TJSONObject ;
      procedure deletar(id : string) ;
      function get(id : string) : TJSONObject ;
    end;

implementation

end.


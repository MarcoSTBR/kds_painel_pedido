unit unitCampoDao;

{$mode delphi}

interface

uses
  Classes, SysUtils, db;
  type
    TCamposDao = record
      Coluna  : string ;
      Tipo    : TFieldType ;
      Tamanho : integer ;
      Primario: boolean ;
      SeNulo  : boolean ;
    end;

implementation

end.


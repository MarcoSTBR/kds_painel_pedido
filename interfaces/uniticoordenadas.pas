unit unitICoordenadas;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;
  type
    ICoordenadas = interface
       function getLeft : integer ;
       procedure setLeft(value : integer) ;
       function getTop : integer ;
       procedure setTop(value : integer) ;
       function getHeight : integer ;
       procedure setHeight(value : integer) ;
       function getWidth : integer ;
       procedure setWidth(value : integer) ;
    end;

implementation

end.


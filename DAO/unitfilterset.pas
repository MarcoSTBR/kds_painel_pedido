unit unitfilterset;

{$mode delphi}

interface

uses
  Classes, SysUtils, fpjson;
  type

    { TFilterSet }
    TFilterSet = class
     private
      JSON : TJSONArray ;
     public
      Constructor Create ;
      procedure clear ;
      procedure add(ncampo, noperador, nveriavel: string) ; overload ;
      procedure add(ncampo, noperador: string; nveriavel: integer) ; overload ;
      procedure add(ncampo, noperador: string; nveriavel: double) ; overload ;
      function getJSONData : TJSONData ;
     end;

implementation

{ TFilterSet }


constructor TFilterSet.Create;
begin
  JSON := TJSONArray.Create ;
end;

procedure TFilterSet.clear;
begin
  JSON.free ;
  JSON := TJSONArray.Create ;
end;

procedure TFilterSet.add(ncampo, noperador, nveriavel: string);
var j : TJSONArray ;
begin
  j := TJSONArray.Create ;
  j.Add(ncampo);
  j.Add(noperador);
  j.Add(nveriavel);
  JSON.Add(j);
end;

procedure TFilterSet.add(ncampo, noperador: string; nveriavel: integer);
var j : TJSONArray ;
begin
  j := TJSONArray.Create ;
  j.Add(ncampo);
  j.Add(noperador);
  j.Add(nveriavel);
  JSON.Add(j);
end;

procedure TFilterSet.add(ncampo, noperador: string; nveriavel: double);
var j : TJSONArray ;
begin
  j := TJSONArray.Create ;
  j.Add(ncampo);
  j.Add(noperador);
  j.Add(nveriavel);
  JSON.Add(j);
end;

function TFilterSet.getJSONData: TJSONData;
begin
  Result := JSON ;
end;

end.


unit unitUtilsSet;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, DB, Controls, windows ;
  type

    { UtilsSet }


    TArguments = array of string;

    UtilsSet = class
      class function ParseRESTURL (const Cmd : string): TArguments;
      class function ParseWebFormsParams (Params : TStrings; const URL : String): TArguments;
      class function ParseJSONErro (codErro : integer ; wsResult : string): string;
      class function ArgumentsString (Arguments : TArguments): string;
      class procedure getJSONDataSet(var Js : TJSONObject ; DataSet : TDataSet) ;
      class function Encoder(txt :string) : string ;
      class function MD5(txt :string) : string ;
      class function TirarAcentos(txt :String) : string ;
      class function getData(d : TDateTime) : string ;
      class function getData(Mask : String ; d : TDateTime) : string ;
      class function getStringData(d: String): TDateTime;
      class function setZerosEsqueda(txt : string ; q : integer) : string ;
      class function GetLocalIPs: String;
      class procedure Arredondarcantos(componente: TWinControl; Y:integer);
      class function StringToDataTime(data : string) : TDateTime;

    end;

implementation
uses {SysTypes, SysUtils,} IdURI, IdGlobal, jsonparser, MD5, dialogs, Winsock ;

{ UtilsSet }

class function UtilsSet.ParseRESTURL(const Cmd: string): TArguments;
Var
     NewCmd       : String;
     ArraySize    : Integer;
     iBar1, IBar2 : Integer;
     Cont         : Integer;
     Function CountExpression(Value : String; Expression : Char) : Integer;
     Var
      I : Integer;
     Begin
      Result := 0;
      For I := 0 To Length(Value) -1 Do
       Begin
        If Value[I] = Expression Then
          Inc(Result);
       End;
     End;
begin
     NewCmd    := Cmd;
     If CountExpression(NewCmd, '/') > 0 Then
      Begin
       ArraySize := CountExpression(NewCmd, '/');
       SetLength(Result, ArraySize);
       NewCmd    := NewCmd + '/';

       iBar1 := Pos ('/', NewCmd);
       Delete (NewCmd, 1, iBar1);

       for Cont := 0 to ArraySize - 1 do begin
         iBar2 := Pos ('/', NewCmd);
         Result [Cont] := TIdURI.URLDecode (Copy (NewCmd, 1, iBar2 - 1), IndyTextEncoding (encUTF8));
         Delete (NewCmd, 1, iBar2);
       end;
      end;
end;

class function UtilsSet.ParseWebFormsParams(Params: TStrings;
  const URL: String): TArguments;
Var
     I   : Integer;
     Cmd : string;
Begin
     SetLength(Result, Params.Count + 1);

     // Extrai nome do ServerMethod
     Cmd := URL + '/';
     I   := Pos ('/', Cmd);
     Delete (Cmd, 1, I);
     I   := Pos ('/', Cmd);
     Result [0] := Copy (Cmd, 1, I - 1);

     // Extrai Parametros
     for I := 0 To Params.Count - 1 do
       Result [I+1] := Copy (Params [I], Pos ('=', Params [I]) + 1, 2000);
     // Result [I+1] := Copy (Params [I], Pos ('=', Params [I]) + 1, 255);

end;

class function UtilsSet.ParseJSONErro(codErro : integer ; wsResult: string): string ;
Var  SB : TJSONObject ;
begin
  SB := TJSONObject.Create ;
  try
    SB.Add('CODRETORNO',codErro);
    SB.Add('MENSAGEM',wsResult);
    Result := SB.AsJSON;
  finally
    SB.Free;
  end;
end;

class function UtilsSet.ArgumentsString(Arguments: TArguments): string;
var i : integer ;
begin
   result := '' ;
   for i:=0 to Length(Arguments)-1 do
    result := result + ' ' + Arguments[i] ;
end;

class procedure UtilsSet.getJSONDataSet(var Js: TJSONObject; DataSet: TDataSet);
type
  USAscii20127 = type AnsiString(20127);
var i : integer ;
    Campo : string ;
begin
 // Js := TJSONObject.Create() ;
  for i:=0 to DataSet.FieldCount -1 do
   begin
     Campo := DataSet.FieldDefs[i].Name;
     if not DataSet.FieldByName(Campo).IsNull then
      begin
       if DataSet.FieldByName(Campo).DataType in [ftString, ftMemo] then
        begin
         if DataSet.FieldByName(Campo).IsNull OR (Trim(DataSet.FieldByName(Campo).AsString) = '') then
            Js.Add(Campo, ' ')
          else Js.Add(Campo, string(USAscii20127(DataSet.FieldByName(Campo).AsString)))
        end else if DataSet.FieldByName(Campo).DataType in [ftDate, ftDateTime] then
           begin
            if DataSet.FieldByName(Campo).IsNull then
             Js.Add(Campo, FormatDateTime('YYYY-MM-DD HH:NN:SS',now))
            else
             Js.Add(Campo, FormatDateTime('YYYY-MM-DD HH:NN:SS',DataSet.FieldByName(Campo).AsDateTime))
           end else begin
             if DataSet.FieldByName(Campo).IsNull then
                Js.Add(Campo, 0)
              else
               Js.Add(Campo, DataSet.FieldByName(Campo).Value);
           end
      end;
   end;
end;

class function UtilsSet.MD5(txt: string): string;
begin
  result := MD5Print(MD5String(txt));
end;


class function UtilsSet.Encoder(txt: string): string;
begin
  result :=  TirarAcentos(txt) ;
end;


class function UtilsSet.TirarAcentos(txt: String): string;
Const ComAcento = 'àâêôûãõáéíóúçüÀÂÊÔÛÃÕÁÉÍÓÚÇÜ';
      SemAcento = 'aaeouaoaeioucuAAEOUAOAEIOUCU';
var iFor : Integer;
    Texto : string ;
begin
  Texto := txt ;
   for iFor := 1 to Length(Texto) do begin
      if Pos(Texto[iFor],ComAcento) <> 0 then
          Texto[iFor] := SemAcento[Pos(Texto[iFor],ComAcento)];
   end;
   Result := Texto;
   //ShowMessage(txt+#13+Texto) ;
end;

class function UtilsSet.getData(d: TDateTime): string;
begin
  result := FormatDateTime('YYYY-MM-DD HH:NN:SS',d) ;
end;

class function UtilsSet.getData(Mask: String; d: TDateTime): string;
begin
  result := FormatDateTime(Mask,d) ;
end;

class function UtilsSet.getStringData(d: String): TDateTime;
begin
  result := StrToDateTime(StringReplace(d,'-','/',[rfReplaceAll])) ;

    // YYYY-MM-DD HH:NN:SS
    // 1234567890123456789
end;

class function UtilsSet.setZerosEsqueda(txt: string ; q : integer): string;
var i : integer ;
begin
  i := q-length(txt) ;
  if q > 0 then
    result := StringOfChar('0',i)+Trim(txt)
   else
    result := txt ;

end;


class function UtilsSet.GetLocalIPs: String;
type
  TaPInAddr = array[0..10] of PInAddr;
  PaPInAddr = ^TaPInAddr;
var
  phe: PHostEnt;
  pptr: PaPInAddr;
  Buffer: array[0..63] of Char;
  I: Integer;
  GInitData: TWSAData;
begin
  WSAStartup($101, GInitData);
    Result := '';
    GetHostName(Buffer, SizeOf(Buffer));
    phe := GetHostByName(Buffer);
    if phe = nil then
      Exit;
    pptr := PaPInAddr(phe^.h_addr_list);
    i := 0;
    while pptr^[i] <> nil do
    begin
      Result := StrPas(inet_ntoa(pptr^[i]^));
      Inc(i);
    end;
    WSACleanup;

end;

class procedure UtilsSet.Arredondarcantos(componente: TWinControl; Y: integer);
var
   BX: TRect;
   mdo: HRGN;
begin
  with componente do
   begin
    BX := ClientRect;
    mdo := CreateRoundRectRgn(BX.Left, BX.Top, BX.Right, BX.Bottom, Y, Y) ;
    Perform(EM_GETRECT, 0, lParam(@BX)) ;
    InflateRect(BX, - 4, - 4) ;
    Perform(EM_SETRECTNP, 0, lParam(@BX)) ;
    SetWindowRgn(Handle, mdo, True) ;
    Invalidate;
   end;
end;

class function UtilsSet.StringToDataTime(data: string): TDateTime;
begin
    //  YYYY-MM-DD HH:NN:SS''
     d := copy(dt, 9, 2) +'/'+ copy(dt, 6, 2)+'/'+ copy(dt, 1, 4)+ ' '+copy(dt, 12, 8) ;
     Result := StrToDateTime(d) ;
end;

end.


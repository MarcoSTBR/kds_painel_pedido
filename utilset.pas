unit utilSet;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows, Forms;
  type
    { TUtilSet }

    TUtilSet = class
      class function GetVersao: string;
      class function getPastaExe : string ;
      class function Zeros(Dados : String ; Quant : Integer): String ;  overload ;
      class function Zeros(Dados : integer ; Quant : Integer): String ;  overload ;
      class function TirarZerosAnteriores(nTxt: string): string;
      class procedure CaixaMensagem(nTxt, nTitulo: string) ;
      class function RunExe(Cmd : string) : boolean ;
      class procedure TecladoVirtual ;
      class function CNPJ(txt : string) : boolean ;
      class function CPF(xCPF : string) : boolean ;
      class procedure CpfOuCNPJ(xCPF_CNPJ: string) ;
   //   class function PrefixoArquivo : string ;
      class function PathWithDelimitador(const APath : String) : String ;
      class function GetMAC : string ;
      Class function Criptar(Src, Action: String): String;
      Class function IntToBoolean(i : integer): boolean ;
      class function getUUID : string ;


    end;


implementation
Uses ShellApi{, unitConfTerminal} ;

{ TUtilSet }

class function TUtilSet.GetVersao: string;
  //function GetBuildInfo:string;
  var
      VerInfoSize: DWORD;
      VerInfo: Pointer;
      VerValueSize: DWORD;
      VerValue: PVSFixedFileInfo;
      Dummy: DWORD;
      V1, V2, V3, V4: Word;
      Prog,ultimo : string;
  begin
    try
      Prog := Application.Exename;
      VerInfoSize := GetFileVersionInfoSize(PChar(prog), Dummy);
      GetMem(VerInfo, VerInfoSize);
      GetFileVersionInfo(PChar(prog), 0, VerInfoSize, VerInfo);
      VerQueryValue(VerInfo, '', Pointer(VerValue), VerValueSize);
      with VerValue^ do
      begin
            V1 := dwFileVersionMS shr 16;
            V2 := dwFileVersionMS and $FFFF;
            V3 := dwFileVersionLS shr 16;
            V4 := dwFileVersionLS and $FFFF;
      end;
      FreeMem(VerInfo, VerInfoSize);
      ultimo := Copy ('100' + IntToStr(v4), 4, 2);

      result := Copy ('100'+IntToStr (v1), 4, 2) + '.' +
                Copy ('100'+IntToStr (v2), 4, 2) + '.' +
                Copy ('100'+IntToStr (v3), 4, 2) + '.' +
                Copy ('100'+IntToStr (v4), 4, 2);

  {original errado quando
    result := Copy (IntToStr (100 + v1), 3, 2) + '.' +
                Copy (IntToStr (100 + v2), 3, 2) + '.' +
                Copy (IntToStr (100 + v3), 3, 2) + '.' +
                Copy (IntToStr (100 + v4), 3, 2);}

    except
      result := '01.00.00' ;
    end;

end;

class function TUtilSet.getPastaExe: string;
begin
  result := ExtractFilePath(Application.ExeName) ;

end;

class function TUtilSet.Zeros(Dados: String; Quant: Integer): String;
begin
  if Quant > length(Trim(Dados)) then
       Result  := StringOfChar('0',Quant - Length(Dados))+trim(Dados)
     else
       Result := Dados ;

end;

class function TUtilSet.Zeros(Dados: integer; Quant: Integer): String;
var  vD : string  ;
begin
  vD := IntToStr(Dados) ;
  if Quant > length(vD) then
    Result := StringofChar('0', Quant - length(vD)) + vD
  else Result := vD  ;
end;

class function TUtilSet.TirarZerosAnteriores(nTxt: string): string;
var i : integer ;
    txt, txtTemp : string ;
    flag : boolean ;
begin
  txt := '' ;
  flag := false ;
  txtTemp := Trim(nTxt) ;
  for i:=1 to length(txtTemp) do
   begin
     if (txtTemp[i] <> '0') or (flag) then
      begin
        txt := txt + txtTemp[i]  ;
        flag := true ;
      end;
   end;
  result := txt ;
end;

class procedure TUtilSet.CaixaMensagem(nTxt, nTitulo: string);
begin
  Application.MessageBox(Pchar(nTxt), Pchar(nTitulo), MB_OK);
end;



class function TUtilSet.RunExe(Cmd: string): boolean;
var
 SUInfo: TStartupInfo;
 ProcInfo: TProcessInformation;
 SEInfo: TShellExecuteInfo;
 ExitCode: DWORD;
begin
       FillChar(SUInfo, SizeOf(SUInfo), #0);
       SUInfo.cb:=SizeOf(SUInfo);
       SUInfo.dwFlags:=STARTF_USESHOWWINDOW;
       SUInfo.wShowWindow:=SW_HIDE;
       Result := CreateProcess(nil,PChar(cmd),nil,nil,false,CREATE_NEW_CONSOLE or NORMAL_PRIORITY_CLASS,nil,nil,SUInfo,ProcInfo);

       if Result then begin
                           WaitForSingleObject(ProcInfo.hProcess, INFINITE);
                           CloseHandle(ProcInfo.hProcess);
                           CloseHandle(ProcInfo.hThread);
                      end;
end;

class procedure TUtilSet.TecladoVirtual;
begin
   //ShellExecute();
    ShellExecute(0,nil, PChar('osk.exe'), nil,nil,1) ;
//   if not RunExe('osk.exe') then CaixaMensagem('Erro! Não foi possível abrir o teclado virtual!', 'Erro');
end;

class function TUtilSet.CNPJ(txt: string): boolean;
{Testa se o CGC é válido ou não}
Var
d1,d4,xx,nCount,fator,resto,digito1,digito2 : Integer;
Check : String;
begin
try
d1 := 0;
d4 := 0;
xx := 1;
for nCount := 1 to Length( txt )-2 do
    begin
    if Pos( Copy( txt, nCount, 1 ), '/-.' ) = 0 then
       begin
       if xx < 5 then
          begin
          fator := 6 - xx;
          end
       else
          begin
          fator := 14 - xx;
          end;
       d1 := d1 + StrToInt( Copy( txt, nCount, 1 ) ) * fator;
       if xx < 6 then
          begin
          fator := 7 - xx;
          end
       else
          begin
          fator := 15 - xx;
          end;
       d4 := d4 + StrToInt( Copy( txt, nCount, 1 ) ) * fator;
       xx := xx+1;
       end;
    end;
    resto := (d1 mod 11);
    if resto < 2 then
       begin
       digito1 := 0;
       end
   else
       begin
       digito1 := 11 - resto;
       end;
   d4 := d4 + 2 * digito1;
   resto := (d4 mod 11);
   if resto < 2 then
      begin
      digito2 := 0;
      end
   else
      begin
      digito2 := 11 - resto;
      end;
   Check := IntToStr(Digito1) + IntToStr(Digito2);
   if Check <> copy(txt,succ(length(txt)-2),2) then
      begin
      Result := False;
      end
   else
      begin
      Result := True;
      end;
except
  result := false ;
end;
end;

class function TUtilSet.CPF(xCPF: string): boolean;

  {Testa se o CPF é válido ou não}
Var
  d1,d4,xx,nCount,resto,digito1,digito2 : Integer;
  Check : String;
Begin
try
  d1 := 0; d4 := 0; xx := 1;
  for nCount := 1 to Length( xCPF )-2 do
      begin
      if Pos( Copy( xCPF, nCount, 1 ), '/-.' ) = 0 then
         begin
         d1 := d1 + ( 11 - xx ) * StrToInt( Copy( xCPF, nCount, 1 ) );
         d4 := d4 + ( 12 - xx ) * StrToInt( Copy( xCPF, nCount, 1 ) );
         xx := xx+1;
         end;
      end;
  resto := (d1 mod 11);
  if resto < 2 then
     begin
     digito1 := 0;
     end
  else
     begin
     digito1 := 11 - resto;
     end;
  d4 := d4 + 2 * digito1;
  resto := (d4 mod 11);
  if resto < 2 then
     begin
     digito2 := 0;
     end
  else
     begin
     digito2 := 11 - resto;
     end;
  Check := IntToStr(Digito1) + IntToStr(Digito2);
  if Check <> copy(xCPF,succ(length(xCPF)-2),2) then
     begin
     Result := False;
     end
  else
     begin
     Result := True;
     end;

  except
  //   Showmessage('Erro ao Verificar CPF ['+xCPF+']') ;
     Result := False;
  end;

end;

class procedure TUtilSet.CpfOuCNPJ(xCPF_CNPJ: string);
begin
  if not (CPF(xCPF_CNPJ)Or CNPJ(xCPF_CNPJ)) then
     raise Exception.Create('CPF ou CNPJ Inválido!');
end;
{
class function TUtilSet.PrefixoArquivo: string;
begin
  Conf_Terminal.Consultar;
  with Conf_Terminal.Item_Conf_Terminal do
    begin
     result := CNPJ+'_'+Zeros(CODIGO,6)+'_'+Zeros(TERMINAL,6)+'_'+NUMEROSAT ;
    end;
end;
}

class function TUtilSet.PathWithDelimitador(const APath : String) : String ;
begin
  Result := Trim(APath) ;
  if Result <> '' then
     if RightStr(Result,1) <> PathDelim then   { Tem delimitador no final ? }
        Result := Result + PathDelim ;
end ;

class function TUtilSet.GetMAC : string ;
type
     TFunc =  function(GUID: PGUID): Longint; stdcall;
var
   Lib: Cardinal;
   func : TFunc ;
   GUID1, GUID2: TGUID;
begin
  Result := '';
  Lib := LoadLibrary('rpcrt4.dll');
  if Lib <> 0 then
  begin
   Func := TFunc(GetProcAddress(Lib, 'UuidCreateSequential')) ;
   if Assigned(Func) then
    begin
    if (Func(@GUID1) = 0) and
       (Func(@GUID2) = 0) and
       (GUID1.D4[2] = GUID2.D4[2]) and
       (GUID1.D4[3] = GUID2.D4[3]) and
       (GUID1.D4[4] = GUID2.D4[4]) and
       (GUID1.D4[5] = GUID2.D4[5]) and
       (GUID1.D4[6] = GUID2.D4[6]) and
       (GUID1.D4[7] = GUID2.D4[7]) then
      begin
      Result :=
        IntToHex(GUID1.D4[2], 2) + '-' +
        IntToHex(GUID1.D4[3], 2) + '-' +
        IntToHex(GUID1.D4[4], 2) + '-' +
        IntToHex(GUID1.D4[5], 2) + '-' +
        IntToHex(GUID1.D4[6], 2) + '-' +
        IntToHex(GUID1.D4[7], 2);
      end;
    end;
  end;

end;

class function TUtilSet.Criptar(Src, Action: String): String;
var KeyLen : Integer;
  KeyPos : Integer;
  OffSet : Integer;
  Dest, Key : String;
  SrcPos : Integer;
  SrcAsc : Integer;
  TmpSrcAsc : Integer;
  Range : Integer;
begin
  if (Src = '') Then
  begin
    Result:= '';
    EXIT
  end;
  Key :=
'YUQL23KL23DF90WI5E1JAS467NMCXXL6JAOAUWWMCL0AOMM4A4VZYW9KHJUI2347EJHJKDF3424SKL K3LAKDJSL9RTIKJ';
  Dest := '';
  KeyLen := Length(Key);
  KeyPos := 0;
  SrcPos := 0;
  SrcAsc := 0;
  Range := 256;
  if (Action = UpperCase('C')) then
  begin
    Randomize;
    OffSet := Random(Range);
    Dest := Format('%1.2x',[OffSet]);
    for SrcPos := 1 to Length(Src) do
    begin
      //Application.ProcessMessages;
      SrcAsc := (Ord(Src[SrcPos]) + OffSet) Mod 255;
      if KeyPos < KeyLen then KeyPos := KeyPos + 1 else KeyPos := 1;
      SrcAsc := SrcAsc Xor Ord(Key[KeyPos]);
      Dest := Dest + Format('%1.2x',[SrcAsc]);
      OffSet := SrcAsc;
    end;
  end
  Else if (Action = UpperCase('D')) then
  begin
    OffSet := StrToInt('$'+ copy(Src,1,2));
    SrcPos := 3;
  repeat
    SrcAsc := StrToInt('$'+ copy(Src,SrcPos,2));
    if (KeyPos < KeyLen) Then KeyPos := KeyPos + 1 else KeyPos := 1;
    TmpSrcAsc := SrcAsc Xor Ord(Key[KeyPos]);
    if TmpSrcAsc <= OffSet then TmpSrcAsc := 255 + TmpSrcAsc - OffSet
    else TmpSrcAsc := TmpSrcAsc - OffSet;
    Dest := Dest + Chr(TmpSrcAsc);
    OffSet := SrcAsc;
    SrcPos := SrcPos + 2;
  until (SrcPos >= Length(Src));
  end;
  Result:= Dest;
end;

class function TUtilSet.IntToBoolean(i: integer): boolean;
begin
  if i = 1 then result := True
   else result := false ;
end;

class function TUtilSet.getUUID: string;
var  gu: TGuid;
     res : string ;
begin
  res    := StringReplace(GUIDToString(gu), '}', '', [rfReplaceAll]) ;
  res    := StringReplace(res, '{', '', [rfReplaceAll]) ;
  Result := res ;
end;

end.


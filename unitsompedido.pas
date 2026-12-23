unit unitSomPedido;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

procedure TocarSomPainel(PainelID: integer);
procedure TocarArquivoSom(const Arquivo: string);

implementation

uses
  IniFiles, Forms, Windows, MMSystem, SyncObjs;

var
  Fila: TStringList;
  Trava: TCriticalSection;
  ThreadSom: TThread = nil;

type
  TThreadSom = class(TThread)
  protected
    procedure Execute; override;
  end;

procedure TThreadSom.Execute;
var Arquivo: string;
begin
  while not Terminated do
  begin
    Arquivo := '';
    Trava.Enter;
    try
      if Fila.Count > 0 then
      begin
        Arquivo := Fila[0];
        Fila.Delete(0);
      end;
    finally
      Trava.Leave;
    end;
    if Arquivo <> '' then
      // SND_SYNC: espera terminar, assim dois paineis nao tocam juntos
      PlaySound(PChar(Arquivo), 0, SND_FILENAME or SND_SYNC or SND_NODEFAULT)
    else
      Sleep(100);
  end;
end;

procedure Enfileirar(const Arquivo: string);
begin
  if (Arquivo = '') or (not FileExists(Arquivo)) then Exit;
  Trava.Enter;
  try
    // nao enfileira o mesmo som varias vezes seguidas
    if Fila.IndexOf(Arquivo) = -1 then
      Fila.Add(Arquivo);
  finally
    Trava.Leave;
  end;
  if ThreadSom = nil then
  begin
    ThreadSom := TThreadSom.Create(False);
    ThreadSom.FreeOnTerminate := False;
  end;
end;

procedure TocarArquivoSom(const Arquivo: string);
begin
  Enfileirar(Arquivo);
end;

procedure TocarSomPainel(PainelID: integer);
var
  INI: TIniFile;
  Arq, Som: string;
  Ativo: integer;
begin
  Arq := ExtractFilePath(Application.ExeName) + 'conf_anequim.ini';
  INI := TIniFile.Create(Arq);
  try
    Ativo := INI.ReadInteger('PAINEL_' + IntToStr(PainelID), 'SomAtivo', 1);
    Som := INI.ReadString('PAINEL_' + IntToStr(PainelID), 'SomNovoPedido', '');
  finally
    INI.Free;
  end;
  if Ativo = 0 then Exit;
  if Som = '' then
    Som := ExtractFilePath(Application.ExeName) + 'pedido.wav';
  Enfileirar(Som);
end;

initialization
  Fila := TStringList.Create;
  Trava := TCriticalSection.Create;

finalization
  if ThreadSom <> nil then
  begin
    ThreadSom.Terminate;
    ThreadSom.WaitFor;
    ThreadSom.Free;
  end;
  Fila.Free;
  Trava.Free;

end.

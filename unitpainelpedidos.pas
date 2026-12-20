unit unitPainelPedidos;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons  ;

type

  { TFrmPainelPedido }

  TFrmPainelPedido = class(TForm)
       Image1: TImage;
       PanelPricipalTopo: TPanel;
       StaticText1: TStaticText;
       Timer1: TTimer;
       procedure FormShow(Sender: TObject);
       procedure Timer1Timer(Sender: TObject);
     private
       FFalhas      : integer ;
       FProcessando : boolean ;
       procedure GravarLog(const Msg : string) ;
     public
       procedure Sair ;

  end;

var
  FrmPainelPedido: TFrmPainelPedido;

implementation
Uses unitGerenciadorDisplay, unitDM ;

const
  INTERVALO_NORMAL = 3000 ;   // ms entre leituras do banco
  INTERVALO_FALHA  = 10000 ;  // ms entre tentativas quando o banco falha

{$R *.lfm}

{ TFrmPainelPedido }

procedure TFrmPainelPedido.FormShow(Sender: TObject);
begin
  // evita recriar os paineis se o form for exibido de novo
  if GerenciadorDisplay <> nil then exit ;
  GerenciadorDisplay := TGerenciadorDisplay.Create ;
  GerenciadorDisplay.ConstruirPaineisSetores ;
  Timer1.Interval := INTERVALO_NORMAL ;
  Timer1.Enabled:=true;
end;

procedure TFrmPainelPedido.Timer1Timer(Sender: TObject);
begin
  if FProcessando then exit ;
  FProcessando := true ;
  try
    try
      GerenciadorDisplay.CarregarContas ;
      if FFalhas > 0 then
       begin
         GravarLog('Banco de dados restabelecido apos '+IntToStr(FFalhas)+' falha(s)') ;
         FFalhas := 0 ;
         Timer1.Interval := INTERVALO_NORMAL ;
       end;
    except
      on E : Exception do
       begin
         inc(FFalhas) ;
         // registra a primeira falha e depois a cada 10, para o log nao crescer sem controle
         if (FFalhas = 1) or (FFalhas mod 10 = 0) then
           GravarLog('Falha ao carregar pedidos ('+IntToStr(FFalhas)+'): '+E.ClassName+': '+E.Message) ;
         Timer1.Interval := INTERVALO_FALHA ;
         try
           DM.Reconectar ;
         except
           // ainda sem conexao; tenta de novo no proximo ciclo
         end;
       end;
    end;
  finally
    FProcessando := false ;
  end;
end;

procedure TFrmPainelPedido.GravarLog(const Msg: string);
var Arq : string ;
    F : TextFile ;
    SR : TSearchRec ;
    Recomecar : boolean ;
begin
  try
    Arq := ExtractFilePath(Application.ExeName)+'PainelPedidos.log' ;
    Recomecar := not FileExists(Arq) ;
    if (not Recomecar) and (FindFirst(Arq, faAnyFile, SR) = 0) then
     begin
       Recomecar := SR.Size > 1048576 ;   // passou de 1 MB: recomeca o arquivo
       FindClose(SR) ;
     end;
    AssignFile(F, Arq) ;
    if Recomecar then Rewrite(F) else Append(F) ;
    try
      WriteLn(F, FormatDateTime('yyyy-mm-dd hh:nn:ss', Now)+' '+Msg) ;
    finally
      CloseFile(F) ;
    end;
  except
    // o log nunca pode derrubar o painel
  end;
end;

procedure TFrmPainelPedido.Sair;
begin
  GerenciadorDisplay.Free;
  Application.Terminate;
end;


end.


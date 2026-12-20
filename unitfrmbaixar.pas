unit unitFrmBaixar;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls;

type

  { TFrmBaixar }

  TFrmBaixar = class(TForm)
    PConfirmar: TPanel;
    PSair: TPanel;
    STTxt: TStaticText;
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure PConfirmarClick(Sender: TObject);
    procedure PSairClick(Sender: TObject);
  private
    res : integer ;
  public
    function Mensagem(txt: string) : integer ;

  end;

var
  FrmBaixar: TFrmBaixar;

implementation
USes Windows ;

{$R *.lfm}

{ TFrmBaixar }

procedure TFrmBaixar.PConfirmarClick(Sender: TObject);
begin
  res:=1;
  Close ;
end;

procedure TFrmBaixar.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_RETURN) or (Key = VK_1) or (Key = VK_NUMPAD1) then
     PConfirmarClick(Sender);
  if (Key = VK_ESCAPE) or (Key = VK_2) or (Key = VK_NUMPAD2) then
     PSairClick(sender);
  if Key = VK_BACK then
     PSairClick(sender);
end;

procedure TFrmBaixar.PSairClick(Sender: TObject);
begin
  Close ;
end;

function TFrmBaixar.Mensagem(txt: string): integer;
begin
  with FrmBaixar do
   begin
      res :=  0 ;
      STTxt.Caption :=  txt;
      ShowModal;
      Result := res ;
   end;
end;

end.


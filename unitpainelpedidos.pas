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
     public
       procedure Sair ;

  end;

var
  FrmPainelPedido: TFrmPainelPedido;

implementation
Uses unitGerenciadorDisplay ;

{$R *.lfm}

{ TFrmPainelPedido }

procedure TFrmPainelPedido.FormShow(Sender: TObject);
begin
  GerenciadorDisplay := TGerenciadorDisplay.Create ;
  GerenciadorDisplay.ConstruirPaineisSetores ;
  Timer1.Enabled:=true;
end;

procedure TFrmPainelPedido.Timer1Timer(Sender: TObject);
begin
    GerenciadorDisplay.CarregarContas ;
end;

procedure TFrmPainelPedido.Sair;
begin
  GerenciadorDisplay.Free;
  Application.Terminate;
end;


end.


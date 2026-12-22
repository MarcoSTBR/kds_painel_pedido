unit unitPaineldaGradeCabecalho;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls, unitEventosPainel, StdCtrls;
  type

    { TPaineldaGradeCabecalho }

    TPaineldaGradeCabecalho = class(TPanel)
      private
        AOwner  : TComponent ;
{        FPedido : string ;
        FData   : TDateTime ;
        FGarcon : string ;
}
        Timer   : TTimer ;
        LabelContaData: TPanel ;
        FTTimerCabecalhoPedidoConta : TTimerCabecalhoPedidoConta ;
        function getAltura: integer;
        procedure setAltura(AValue: integer);
        procedure Timer1Timer(Sender: TObject);
      public
        Shape         : TShape;
        LabelConta    : TLabel ;
        LabelData     : TLabel ;
        Data          : TDateTime ;
        LimiteMax     : integer ;
        LimiteCritico : integer ;
        constructor Create(TheOwner: TComponent); override ;
        destructor Destroy; override;
      published
       property onTimerCabecalhoPedidoConta : TTimerCabecalhoPedidoConta read FTTimerCabecalhoPedidoConta write FTTimerCabecalhoPedidoConta ;
    end;

implementation
Uses Dialogs, Controls, Graphics, unitGradedoPainel ;

{ TPaineldaGradeCabecalho }

function TPaineldaGradeCabecalho.getAltura: integer;
begin
   result := Height ;
end;

procedure TPaineldaGradeCabecalho.setAltura(AValue: integer);
begin
  Height:=AValue;
end;

procedure TPaineldaGradeCabecalho.Timer1Timer(Sender: TObject);
begin
  if assigned(FTTimerCabecalhoPedidoConta) then
       FTTimerCabecalhoPedidoConta(self)

end;

constructor TPaineldaGradeCabecalho.Create(TheOwner: TComponent)  ;
begin
  inherited Create(TheOwner);
  AOwner       := TheOwner ;
  Height       := 50;
  Align        := alTop;
  Caption      := 'Aguardando Pedido' ;
  Shape        := TShape.Create(self);
  Shape.Parent := Self;
  Shape.Shape  := stCircle ;
  Shape.Align  := alLeft;

  Timer := TTimer.Create(TheOwner);
  Timer.OnTimer   := @Timer1Timer ;
  Timer.Enabled   :=true;
  Self.Color      := clBlack ;
  Self.Font.Color := clWhite;
  Self.Font.Style := [fsBold];

  LabelContaData   := TPanel.Create(self);
  LabelContaData.Parent  := Self;
  LabelContaData.ParentColor  := True;
  LabelContaData.BevelOuter  := bvNone;

  LabelContaData.Align   := alClient;

  LabelConta         := TLabel.Create(LabelContaData);
  LabelConta.Parent  := LabelContaData ;
  LabelConta.AutoSize:= False ;
  LabelConta.Align   := alClient;

  LabelData          := TLabel.Create(LabelContaData);
  LabelData.Parent   := LabelContaData ;
  LabelData.AutoSize := False ;
  LabelData.Align    := alBottom;


end;

destructor TPaineldaGradeCabecalho.Destroy;
begin
  Timer.Enabled:=FALSE;
  Timer.Free;
  FreeAndNil(Shape);
  FreeAndNil(LabelData) ;
  FreeAndNil(LabelConta) ;
  FreeAndNil(LabelContaData);
  inherited Destroy;
end;

end.


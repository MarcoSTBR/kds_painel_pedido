unit unitPaineldaGrade;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls, unitPaineldaGradeCabecalho, unitPaineldaGradeCorpo,
  StdCtrls, unitEventosPainel, unitPedidoConta;
  type

    { TPaineldaGrade }

    TPaineldaGrade = class(TPanel)
     private
       AWner : TObject ;
       FFoco  : boolean ;
       function GetFoco: boolean;
       procedure onEntrar(Sender : TObject) ;
       procedure onSair(Sender : TObject) ;
       procedure onClick(Sender : TObject) ;
       procedure onKey(Sender: TObject; var Key: Word; Shift: TShiftState) ;
       procedure SetFoco(AValue: boolean);
     public
      PedidoConta : TPedidoConta ;
      Cabecalho   : TPaineldaGradeCabecalho ;
      Corpo       : TPaineldaGradeCorpo ;
      constructor Create(TheOwner: TComponent); override ;
      destructor Destroy; override;
      published
       property Foco  : boolean read GetFoco write SetFoco ;
    end;

implementation
Uses Controls, unitGradedoPainel, Graphics, Dialogs ;

{ TPaineldaGrade }

procedure TPaineldaGrade.onClick(Sender: TObject);
begin
   if Assigned(TGradeDoPainel(AWner).onPedidoContaClick) then
    TGradeDoPainel(AWner).onPedidoContaClick(PedidoConta) ;
end;

procedure TPaineldaGrade.onKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
 if Assigned(TGradeDoPainel(AWner).onPainelKeyEvent) then
    TGradeDoPainel(AWner).onPainelKeyEvent(Sender, Key, Shift) ;
end;

procedure TPaineldaGrade.SetFoco(AValue: boolean);
begin
  FFoco := AValue ;
  if FFoco then
      Cabecalho.Color:= clGray
     else  Cabecalho.Color:= clBlack ;
end;

procedure TPaineldaGrade.onEntrar(Sender: TObject);
begin
   Cabecalho.Color:= clGray;

end;

function TPaineldaGrade.GetFoco: boolean;
begin
  result := FFoco ;
end;

procedure TPaineldaGrade.onSair(Sender: TObject);
begin
  Cabecalho.Color:= clBlack;
end;

constructor TPaineldaGrade.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  AWner            := TheOwner ;
  Cabecalho        := TPaineldaGradeCabecalho.Create(self) ;
  Cabecalho.Parent := Self;
  Cabecalho.Align  := alTop;
  Cabecalho.Height := 40;

  Cabecalho.OnClick:=@onClick;

  Corpo            := TPaineldaGradeCorpo.Create(self) ;
  Corpo.Parent     := Self;
  Corpo.Align      := alClient;
  Corpo.OnClick    :=@onClick;

  Ffoco             := false ;
{
  Button1          := TButton.Create(self);
  Button1.Parent   := Self;
  Button1.Align    := alTop;
  Button1.Height   := 2;
  Button1.OnClick  := @onClick ;
  Button1.OnEnter  := @onEntrar;
  Button1.OnExit   := @onSair;
  Button1.OnKeyDown   := @onKey;
//  Button1.OnKeyUp   := @onKey;
}
end;

destructor TPaineldaGrade.Destroy;
begin
  Cabecalho.Free;
  Corpo.Free;
  inherited Destroy;
end;

end.


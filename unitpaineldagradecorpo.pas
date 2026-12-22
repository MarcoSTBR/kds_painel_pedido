unit unitPaineldaGradeCorpo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls, StdCtrls, Graphics;
  Type
     TPaineldaGradeCorpo = class(TPanel)
       StaticText: TStaticText;
       FIndicador: TPaintBox;
       constructor Create(TheOwner: TComponent); override;
       destructor Destroy; override;
       procedure AvancarScroll;
       procedure ReiniciarScroll;
     private
       FLinhas: TStringList;
       FIndicadorTexto: string;
       FTexto: string;
       FPrimeira: integer;
       FEstado: integer;
       FContador: integer;
       FIndice: integer;
       FAtualizando: boolean;
       function getFont: TFont;
       procedure setFont(AValue: TFont);
       procedure SetTexto(AValue: string);
       function LinhasVisiveis: integer;
       function Capacidade: integer;
       function MaxPrimeira: integer;
       procedure AtualizarExibicao;
       procedure IndicadorPaint(Sender: TObject);
     protected
       procedure Resize; override;
     published
       property Font : TFont read getFont write setFont ;
       property Texto: string read FTexto write SetTexto;
       property Indice: integer read FIndice write FIndice;
     end;

implementation
Uses Controls;
const
  TICKS_PAUSA = 8;
  TICKS_LINHA = 3;

constructor TPaineldaGradeCorpo.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  Align := alClient;
  Color := clGray ;
  FLinhas := TStringList.Create;
  StaticText := TStaticText.Create(TheOwner);
  StaticText.Parent := self;
  StaticText.Align := alClient;
  FIndicador := TPaintBox.Create(TheOwner);
  FIndicador.Parent := self;
  FIndicador.Align := alNone;
  FIndicador.Anchors := [akLeft, akTop];
  FIndicador.Width := 70;
  FIndicador.Height := 16;
  FIndicador.OnPaint := @IndicadorPaint;
  FIndicador.Visible := False;
end;

destructor TPaineldaGradeCorpo.Destroy;
begin
  FLinhas.Free;
  FIndicador.Free;
  StaticText.Free ;
  inherited Destroy;
end;

function TPaineldaGradeCorpo.getFont: TFont;
begin
  Result := StaticText.Font;
end;

procedure TPaineldaGradeCorpo.setFont(AValue: TFont);
begin
  StaticText.Font.Assign(AValue) ;
  AtualizarExibicao;
end;

procedure TPaineldaGradeCorpo.SetTexto(AValue: string);
begin
  if FTexto = AValue then begin AtualizarExibicao; Exit; end;
  FTexto := AValue;
  FLinhas.Text := StringReplace(AValue, #13, #13#10, [rfReplaceAll]);
  ReiniciarScroll;
end;

procedure TPaineldaGradeCorpo.ReiniciarScroll;
begin
  FPrimeira := 0;
  FEstado := 0;
  FContador := TICKS_PAUSA + (FIndice mod 6) * 2;
  AtualizarExibicao;
end;

function TPaineldaGradeCorpo.LinhasVisiveis: integer;
var AlturaLinha: integer;
begin
  Canvas.Font.Assign(StaticText.Font);
  AlturaLinha := Canvas.TextHeight('Ag');
  if AlturaLinha <= 0 then AlturaLinha := 1;
  Result := StaticText.ClientHeight div AlturaLinha;
  if Result < 1 then Result := 1;
end;

function TPaineldaGradeCorpo.Capacidade: integer;
begin
  Result := LinhasVisiveis;
  if Result < 1 then Result := 1;
end;

function TPaineldaGradeCorpo.MaxPrimeira: integer;
begin
  Result := FLinhas.Count - Capacidade;
  if Result < 0 then Result := 0;
end;

procedure TPaineldaGradeCorpo.AtualizarExibicao;
var i, Ultima, Restam: integer; Txt: string;
begin
  if FAtualizando then Exit;
  if not Assigned(StaticText) then Exit;
  FAtualizando := True;
  try
  if FPrimeira > MaxPrimeira then FPrimeira := MaxPrimeira;
  if FPrimeira < 0 then FPrimeira := 0;
  Txt := '';
  Ultima := FPrimeira + Capacidade - 1;
  if Ultima > FLinhas.Count - 1 then Ultima := FLinhas.Count - 1;
  for i := FPrimeira to Ultima do
  begin
    if Txt <> '' then Txt := Txt + #13;
    Txt := Txt + FLinhas[i];
  end;
  Restam := FLinhas.Count - (Ultima + 1);
  StaticText.Caption := Txt;
  if FLinhas.Count > Capacidade then
  begin
    FIndicador.Font.Assign(StaticText.Font);
    FIndicador.Font.Size := StaticText.Font.Size * 2 div 3;
    if FIndicador.Font.Size < 8 then FIndicador.Font.Size := 8;
    FIndicador.Font.Color := clGray;
    if Restam > 0 then FIndicadorTexto := ' >> +' + IntToStr(Restam) + ' '
    else FIndicadorTexto := ' << ';
    Canvas.Font.Assign(FIndicador.Font);
    if (FIndicador.Left <> ClientWidth - 71) or
       (FIndicador.Top <> ClientHeight - Canvas.TextHeight('Ag') - 1) then
      FIndicador.SetBounds(ClientWidth - 71,
        ClientHeight - Canvas.TextHeight('Ag') - 1,
        70, Canvas.TextHeight('Ag'));
    FIndicador.Visible := True;
    FIndicador.BringToFront;
    FIndicador.Invalidate;
  end
  else FIndicador.Visible := False;
  finally
    FAtualizando := False;
  end;
end;

procedure TPaineldaGradeCorpo.IndicadorPaint(Sender: TObject);
begin
  FIndicador.Canvas.Brush.Color := clWhite;
  FIndicador.Canvas.FillRect(FIndicador.ClientRect);
  FIndicador.Canvas.Font.Assign(FIndicador.Font);
  FIndicador.Canvas.TextOut(
    FIndicador.Width - FIndicador.Canvas.TextWidth(FIndicadorTexto) - 1,
    0, FIndicadorTexto);
end;

procedure TPaineldaGradeCorpo.AvancarScroll;
begin
  if not Visible then Exit;
  if MaxPrimeira <= 0 then
  begin
    if FPrimeira <> 0 then ReiniciarScroll;
    Exit;
  end;
  Dec(FContador);
  if FContador > 0 then Exit;
  case FEstado of
    0: begin FEstado := 1; FContador := TICKS_LINHA; end;
    1: begin
         Inc(FPrimeira);
         if FPrimeira >= MaxPrimeira then
         begin
           FPrimeira := MaxPrimeira;
           FEstado := 2;
           FContador := TICKS_PAUSA;
         end
         else FContador := TICKS_LINHA;
         AtualizarExibicao;
       end;
    2: ReiniciarScroll;
  end;
end;

procedure TPaineldaGradeCorpo.Resize;
begin
  inherited Resize;
  AtualizarExibicao;
end;

end.

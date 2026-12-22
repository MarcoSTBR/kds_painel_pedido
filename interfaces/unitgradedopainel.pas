unit unitGradedoPainel;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls, unitPaineldaGrade,
  unitPedidoConta, unitEventosPainel, Controls;
  type

    { TGradeDoPainel }

   // TAddItemDisplay = procedure(PedidoConta : TPedidoConta ; Painel : TPaineldaGrade) of object;



    TGradeDoPainel = class(TPanel)
     private
       AOwner               : TObject ;
       FFoco                : boolean ;
       FPedidoContaClick    : TPedidoContaClick ;
       FPainelKeyEvent      : TKeyEvent ;
       FEnviarPaginaInicial : TEnviarMensagem ;
       FEnviarPaginaFinal   : TEnviarMensagem ;
       FPaginacao           : TPainelPaginacao ;

       FColunas             : integer ;
       FLinhas              : integer ;
       FMargem              : integer ;
       FEspacamento         : integer ;

       FAlturaCabecalho     : integer ;
       FTamanhoFonteCabecalho : integer ;
       ListItens            : TStringList ;
       FAddItemDisplay      : TAddItemDisplay ;
       FTimerCabecalhoPedidoConta : TTimerCabecalhoPedidoConta ;
       FTimerScroll : TTimer ;
       procedure TimerScrollTimer(Sender: TObject) ;
       procedure criar_paineis ;
       procedure setColunas(AValue: integer);
       procedure SetFoco(AValue: boolean);
       procedure SetLinhas(AValue: integer);
       function getMax : integer ;
       procedure CarregarItens ;
       procedure setTimerCabecalhoPedidoConta(AValue: TTimerCabecalhoPedidoConta);
       function getFocoNumItem : integer ;
     protected
//       PainelPrincipal : TPanel ;
       Pagina  : integer ;
//       Posicao : integer ;
     public
       ListPaineis  : array of TPaineldaGrade ;
       function getFocado : integer ;
       procedure dimensionar ;
       procedure AlinharPaineis ;
       procedure PaginaAnterior ;
       procedure PaginaPosterior ;
       procedure Next ;
       procedure Prior ;
       function getPaginaAtual : integer ;
       function getPaineldaGradeFocado : TPaineldaGrade ;
       procedure AddLista(list : TStringList) ;
       Constructor Create(TheOwner: TComponent) ; override ;
     published
       property Colunas: integer read FColunas write setColunas ;
       property Linhas : integer read FLinhas write SetLinhas ;
       property Margem : integer read FMargem write FMargem ;
       property Espacamento : integer read FEspacamento write FEspacamento ;
       property AddItemDisplay : TAddItemDisplay read FAddItemDisplay write FAddItemDisplay;
       property onTimerCabecalhoPedidoConta : TTimerCabecalhoPedidoConta read FTimerCabecalhoPedidoConta write setTimerCabecalhoPedidoConta;
       property onEnviarPaginaInicial : TEnviarMensagem read FEnviarPaginaInicial write FEnviarPaginaInicial;
       property onEnviarPaginaFinal : TEnviarMensagem read FEnviarPaginaFinal write FEnviarPaginaFinal;
       property onPedidoContaClick : TPedidoContaClick  read  FPedidoContaClick write FPedidoContaClick ;
       property onPainelKeyEvent : TKeyEvent read FPainelKeyEvent write FPainelKeyEvent;
       property Foco             : boolean read FFoco write SetFoco;

       property AlturaCabecalho        : integer read FAlturaCabecalho write FAlturaCabecalho ;
       property TamanhoFonteCabecalho  : integer read FTamanhoFonteCabecalho write FTamanhoFonteCabecalho ;
       property onPaginacao            : TPainelPaginacao read FPaginacao write FPaginacao;


     end;

implementation
uses Dialogs, unitPainelSetor ;
{ TGradeDoPainel }

procedure TGradeDoPainel.criar_paineis;
var i : integer ;
    Painel : TPaineldaGrade ;
begin
  Pagina := 1;
  for i:=Low(ListPaineis) to High(ListPaineis) do
     ListPaineis[i].Free;
  SetLength(ListPaineis, getMax) ;
  for i:=Low(ListPaineis) to High(ListPaineis) do
   begin
    //Painel       := TPaineldaGrade.Create(PainelPrincipal, self) ;
    //Painel.Parent:= PainelPrincipal ;
    Painel       := TPaineldaGrade.Create(self) ;
    Painel.Parent:= SELF ;
    Painel.Corpo.Indice := i ;
    ListPaineis[i] := Painel ;
   end;
  AlinharPaineis;
end;

procedure TGradeDoPainel.setColunas(AValue: integer);
begin
  if FColunas=AValue then Exit;
  FColunas:=AValue;
  criar_paineis;
end;

procedure TGradeDoPainel.SetFoco(AValue: boolean);
var i : integer ;
begin
  FFoco := AValue ;
  if FFoco then
   begin
    for i:=Low(ListPaineis) to High(ListPaineis) do
      if i=0 then
       begin
        ListPaineis[i].Foco:=true ;
       end else begin
          ListPaineis[i].Foco:=false;
       end;

   end else begin
     for i:=Low(ListPaineis) to High(ListPaineis) do
       if i=0 then ListPaineis[i].Foco:=false
   end;
end;

procedure TGradeDoPainel.SetLinhas(AValue: integer);
begin
  if FLinhas=AValue then Exit;
  FLinhas:=AValue;
  criar_paineis;
end;

function TGradeDoPainel.getMax: integer;
begin
  Result := FColunas * FLinhas;
end;

procedure TGradeDoPainel.CarregarItens;
var i, posicaoItem, ultima : integer ;
    PedidoConta : TPedidoConta ;
begin
//  posicaoItem := FPosicao ;
  // se a lista encolheu (pedido baixado/removido), nao deixa a pagina fora do intervalo
  if (getMax > 0) and Assigned(ListItens) then
   begin
     ultima := ListItens.Count div getMax ;
     if (ListItens.Count mod getMax) <> 0 then inc(ultima) ;
     if ultima < 1 then ultima := 1 ;
     if Pagina > ultima then Pagina := ultima ;
   end;
  posicaoItem := (Pagina * getMax) - getMax ;
  for i:= Low(ListPaineis) to High(ListPaineis) do
    begin
      if ListItens.Count > posicaoItem then
        begin
           PedidoConta := TPedidoConta(ListItens.Objects[posicaoItem]) ;
           ListPaineis[i].PedidoConta             := PedidoConta ;
           ListPaineis[i].Cabecalho.LimiteCritico := TPainelSetor(AOwner).TEMPO_CRITICO;
           ListPaineis[i].Cabecalho.LimiteMax     := TPainelSetor(AOwner).TEMPO_MAX;
           ListPaineis[i].Visible                 := True ;
           FAddItemDisplay(ListPaineis[i]) ;
           inc(posicaoItem) ;
        end else ListPaineis[i].Visible := False   ;
    end;

end;

procedure TGradeDoPainel.setTimerCabecalhoPedidoConta(
  AValue: TTimerCabecalhoPedidoConta);
var i : integer ;
begin
  if FTimerCabecalhoPedidoConta=AValue then Exit;
  FTimerCabecalhoPedidoConta:=AValue;
  for i:= Low(ListPaineis) to High(ListPaineis) do
    begin
      ListPaineis[i].Cabecalho.onTimerCabecalhoPedidoConta := FTimerCabecalhoPedidoConta ;
    end;
  FTimerCabecalhoPedidoConta:=AValue;
end;

procedure TGradeDoPainel.dimensionar;
begin
  criar_paineis;
  AlinharPaineis;
end;

procedure TGradeDoPainel.AlinharPaineis;
var i, Lin, Col, cLeft : integer ;
    Painel : TPaineldaGrade ;
begin
    Lin      := 1 ;
    Col      := 0 ;
    cLeft    := FMargem ;
    for i:= Low(ListPaineis) to High(ListPaineis) do
      begin
        Painel       := ListPaineis[i] ;

        Painel.Top   := Lin ;//+ FMargem ;
        Painel.Left  := cLeft + FEspacamento ;
        Painel.Width := (Width div FColunas) - (FEspacamento * 1) - (FMargem * 1) ;
        Painel.Height:= (Height div FLinhas) - (FEspacamento * 1) - (FMargem * 2) ;
        inc(Col) ;
        if (Col = FColunas) then
          begin
             Lin   := Lin + Painel.Height + FEspacamento  ;
             cLeft := 1 + FMargem ;
             Col   := 0 ;
          end else begin
             cLeft := cLeft + Painel.Width + FMargem ;
          end;
        Painel.Cabecalho.Height  :=  FAlturaCabecalho  ;
        Painel.Cabecalho.LabelConta.Font.Size  :=  FTamanhoFonteCabecalho  ;
        Painel.Cabecalho.LimiteCritico  :=  TPainelSetor(AOwner).TEMPO_CRITICO ;
        Painel.Cabecalho.LimiteMax      :=  TPainelSetor(AOwner).TEMPO_MAX ;
      // Painel.Caption := 'CRIOU '+iNTtOsTR(col)+'' +iNTtOsTR(lin);
      //  ShowMessage( 'ALINHOU') ;
      end;
end;


function TGradeDoPainel.getFocoNumItem: integer;
var max : integer ;
begin
   max := (Pagina * getMax) - getMax;
   result := max + getFocado+1 ;
end;


procedure TGradeDoPainel.PaginaAnterior;
begin
  if pagina = 1 then
    if assigned(FEnviarPaginaInicial) then FEnviarPaginaInicial('Página Inicial') ;
  if Pagina > 1 then
    begin
      Pagina := pagina - 1 ;

    end;
  CarregarItens ;
  if Assigned(FPaginacao) then FPaginacao(Pagina, getFocoNumItem, ListItens.Count) ;
end;

procedure TGradeDoPainel.PaginaPosterior;
var p : integer ;
begin
  p := ListItens.Count div getMax ;
  if ((ListItens.Count mod getMax) <> 0) then
     inc(p) ;
  if (Pagina < p)  then
     begin
       Pagina := Pagina + 1 ;

     end else
    if assigned(FEnviarPaginaFinal) then FEnviarPaginaFinal('Página Final') ;
  CarregarItens ;
  if Assigned(FPaginacao) then FPaginacao(Pagina, getFocoNumItem, ListItens.Count) ;
end;

procedure TGradeDoPainel.Next;
var i : integer ;
begin
   i := getFocado ;
   if (i+1) <= High(ListPaineis) then
     begin
      if ListPaineis[i+1].Visible then
        begin
          if i > -1 then
             ListPaineis[i].Foco:=False ;
          ListPaineis[i+1].Foco:=true;
        end;
     end;
   if Assigned(FPaginacao) then FPaginacao(Pagina, getFocoNumItem, ListItens.Count) ;
end;

procedure TGradeDoPainel.Prior;
var i : integer ;
begin
  i := getFocado ;
  if (i-1) > -1 then
    begin
     ListPaineis[i].Foco:=False ;
     ListPaineis[i-1].Foco:=true;
    end ;
  if Assigned(FPaginacao) then FPaginacao(Pagina, getFocoNumItem, ListItens.Count) ;
end;

function TGradeDoPainel.getFocado: integer;
var i, r : integer ;
begin
  r := -1 ;
  for i:= Low(ListPaineis) to High(ListPaineis) do
    if ListPaineis[i].Foco and ListPaineis[i].Visible then
       r := i ;
  result := r ;
end;

function TGradeDoPainel.getPaginaAtual: integer;
begin
   result := Pagina ;
end;

function TGradeDoPainel.getPaineldaGradeFocado: TPaineldaGrade;
begin
   result := ListPaineis[getFocado];
end;

procedure TGradeDoPainel.AddLista(list: TStringList);
begin
   ListItens := list ;
   CarregarItens;
  if Assigned(FPaginacao) then FPaginacao(Pagina, getFocoNumItem, ListItens.Count) ;
end;

procedure TGradeDoPainel.TimerScrollTimer(Sender: TObject);
var i: integer;
begin
  for i := Low(ListPaineis) to High(ListPaineis) do
    if ListPaineis[i].Visible then
      ListPaineis[i].Corpo.AvancarScroll;
end;

constructor TGradeDoPainel.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner) ;
  FTimerScroll := TTimer.Create(Self);
  FTimerScroll.Interval := 500;
  FTimerScroll.OnTimer := @TimerScrollTimer;
  FTimerScroll.Enabled := True;
  AOwner           := TheOwner ;
  FColunas         := 5 ;
  FLinhas          := 2 ;
  FEspacamento     := 1 ;
  FMargem          := 5 ;
  criar_paineis ;
end;

end.


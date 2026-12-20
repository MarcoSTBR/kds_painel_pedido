unit unitPainelSetor;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls, unitPainelPedidos,
  unitGradedoPainel, fpjson, StdCtrls, unitEventosPainel ;
  type

    { TPainelSetor }


    TPainelSetor = class(TPanel)
      private
        AOwner             : TObject ;
        FID                : INTEGER ;
        FDESCRICAO         : STRING ;
        FTEMPO_MAX         : INTEGER ;
        FTEMPO_CRITICO     : INTEGER ;
        FCONTAS            : TStringList ;
        FPainelSetorChange : TPainelSetorChange ;
        procedure SetDESCRICAO(AValue: STRING);
        procedure ControlelKeyDown(Sender: TObject; var Key: Word;
                            Shift: TShiftState);
        procedure SelecionarFocado ;
        procedure paginar(pagina : integer ; item, max : integer) ;
        procedure SetTEMPO_CRITICO(AValue: INTEGER);
        procedure SetTEMPO_MAX(AValue: INTEGER);
        procedure SetCabecalho ;
      public
        Cabecalho      : TPanel ;
        CabecalhoTexto : TLabel ;
        Controler      : TLabel ;
        GradedoPainel  : TGradedoPainel ;
        EditControle   : TEdit ;
        Carregado      : boolean ;   // ja desenhou ao menos uma vez
        procedure Enter(Sender : TObject) ;
        procedure Exit(Sender : TObject) ;

        constructor Create(nOwner : TComponent); override ;
        destructor destroy; override;
        procedure Display() ;
      published
        property ID                : INTEGER read FID write FID ;
        property DESCRICAO         : STRING read FDESCRICAO write SetDESCRICAO ;
        property TEMPO_MAX         : INTEGER read FTEMPO_MAX write SetTEMPO_MAX ;
        property TEMPO_CRITICO     : INTEGER read FTEMPO_CRITICO write SetTEMPO_CRITICO ;
        property CONTAS            : TStringList read FCONTAS write FCONTAS ;
        property PainelSetorChange : TPainelSetorChange read FPainelSetorChange write FPainelSetorChange ;
    end;

implementation
Uses Controls, unitPedidoConta, Graphics, windows ;

procedure TPainelSetor.SetDESCRICAO(AValue: STRING);
begin
//  if FDESCRICAO=AValue then Exit;
  FDESCRICAO:=AValue;
  SetCabecalho;
end;

procedure TPainelSetor.SetTEMPO_CRITICO(AValue: INTEGER);
begin
//  if FTEMPO_CRITICO=AValue then Exit;
  FTEMPO_CRITICO:=AValue;
  SetCabecalho;
end;

procedure TPainelSetor.SetTEMPO_MAX(AValue: INTEGER);
begin
//  if FTEMPO_MAX=AValue then Exit;
  FTEMPO_MAX:=AValue;
  SetCabecalho;
end;

procedure TPainelSetor.SetCabecalho;
begin
  CabecalhoTexto.Caption := FDESCRICAO+' de '+FormatFloat('00', FTEMPO_CRITICO) + ' até '+FormatFloat('00', FTEMPO_MAX)+' min.'  ;

end;


procedure TPainelSetor.ControlelKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
     try
       SelecionarFocado ;

     except
     end;

  if (Key = VK_LEFT) or (Key = VK_NUMPAD4) then
       GradedoPainel.Prior;
  if (Key = VK_RIGHT) or (Key = VK_NUMPAD6)  then
      GradedoPainel.Next;

  if (Key = VK_UP) or (Key = VK_NUMPAD8) then
       GradedoPainel.PaginaAnterior ;
  if (Key = VK_DOWN) or (Key = VK_NUMPAD2) then
       GradedoPainel.PaginaPosterior ;

  if (Key = VK_HOME) or (Key = VK_NUMPAD9) or (Key = VK_PRIOR) then
   begin
       keybd_event(VK_SHIFT,$45, KEYEVENTF_EXTENDEDKEY, 0);
       //Pressiona o Tab
       keybd_event(VK_TAB,$45, KEYEVENTF_EXTENDEDKEY, 0);
       //Solta o Tab
       keybd_event(VK_TAB,$45, KEYEVENTF_EXTENDEDKEY or KEYEVENTF_KEYUP, 0);
       //Solta o Alt esquerdo
       keybd_event(VK_SHIFT,$45, KEYEVENTF_EXTENDEDKEY or KEYEVENTF_KEYUP, 0);

   end;
  if (Key = VK_END) or (Key = VK_NUMPAD3) or  (Key = VK_NEXT) then
       Key := VK_TAB
   else
     Key := &0 ;
end;

procedure TPainelSetor.SelecionarFocado;
begin
  if Assigned(GradedoPainel.onPedidoContaClick) then
      GradedoPainel.onPedidoContaClick(GradedoPainel.getPaineldaGradeFocado.PedidoConta) ;
end;

procedure TPainelSetor.paginar(pagina: integer; item, max: integer);
begin
   Controler.Caption:= ' Pagina '+IntToStr(pagina)+' ( '+inttostr(item)+' / '+inttostr(max)+' )  ' ;

end;

procedure TPainelSetor.Enter(Sender: TObject);
begin
   Cabecalho.Color    :=  clGray ;
   CabecalhoTexto.Font.Color := clWhite ;
   Controler.Font.Color      := clWhite ;

   GradedoPainel.Foco := true;
end;

procedure TPainelSetor.Exit(Sender: TObject);
begin
   Cabecalho.Color           := clWhite ;
   CabecalhoTexto.Font.Color := clBlack ;
   Controler.Font.Color      := clBlack ;
   GradedoPainel.Foco        := false;
end;

{ TPainelSetor }
constructor TPainelSetor.Create(nOwner: TComponent);
begin
   inherited Create(nOwner) ;
   AOwner           := nOwner  ;
   Cabecalho        := TPanel.Create(self) ;
   Cabecalho.Parent := self ;
   Cabecalho.Align  := alTop ;
   Cabecalho.Height := 40 ;


   CabecalhoTexto        := TLabel.Create(Cabecalho) ;
   CabecalhoTexto.Parent := Cabecalho;
   CabecalhoTexto.Align  := alLeft;
   CabecalhoTexto.ParentColor:=true;
   CabecalhoTexto.Font.Style:= [fsBold];

   EditControle          := TEdit.Create(Cabecalho) ;
   EditControle.Parent   := Cabecalho;
   EditControle.Align    := alLeft;
   EditControle.Width    := 3;
   EditControle.Color    := Cabecalho.Color ;
   EditControle.OnEnter  := @Enter ;
   EditControle.OnExit   := @Exit;
   EditControle.OnKeyDown:= @ControlelKeyDown;

   Controler             := TLabel.Create(Cabecalho) ;
   Controler.Parent      := Cabecalho;
   Controler.Align       := alRight;
   Controler.Width       := 50;

   Controler.ParentColor := true;
   Controler.Font.Style  := [fsBold];
   Controler.Caption     := 'Pagina 1';

   GradedoPainel         := TGradedoPainel.Create(self) ;
   GradedoPainel.Parent  := self ;
   GradedoPainel.Align   := alClient;
   GradedoPainel.onPaginacao  := @paginar;
   FCONTAS               := TStringList.Create ;
end;

destructor TPainelSetor.destroy;
begin
  FreeAndNil(Cabecalho);
  FreeAndNil(EditControle);
  FreeAndNil(Controler);

  FreeAndNil(GradedoPainel);

  FreeAndNil(FCONTAS) ;
  inherited destroy;
end;

procedure TPainelSetor.Display();
begin
  GradedoPainel.AddLista(contas);
end;


end.



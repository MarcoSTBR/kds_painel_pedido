unit unitFrmConfiguracaoPainel;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, Grids,
  ExtCtrls, StdCtrls, Buttons, rxspin;

type

  { TFrmConfiguracaoPainel }

  TFrmConfiguracaoPainel = class(TForm)
    Grade_FonteCabecalho: TRxSpinEdit;
    Grade_NumeroColunas: TRxSpinEdit;
    Grade_NumeroLinhas: TRxSpinEdit;
    Grade_TamFont: TRxSpinEdit;
    Label1: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    LabelFont: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Grade_AlturaCabecalho: TRxSpinEdit;
    Label9: TLabel;
    Painel_TamanhoFontCabecalho: TRxSpinEdit;
    Painel_TamanhoFontPainel: TRxSpinEdit;
    Painel_Left: TRxSpinEdit;
    Painel_Width: TRxSpinEdit;
    Painel_Height: TRxSpinEdit;
    Painel_AlturaCabecalho: TRxSpinEdit;
    RGpainel: TRadioGroup;
    Painel_Top: TRxSpinEdit;
    SBGravar: TSpeedButton;
    SBSair: TSpeedButton;
    procedure FormShow(Sender: TObject);
    procedure Gravar(Sender: TObject);
    procedure Change(Sender: TObject);
    procedure RGpainelSelectionChanged(Sender: TObject);
    procedure SBSairClick(Sender: TObject);
  private
     EditSom : TEdit ;
     ChkSomAtivo : TCheckBox ;
     BtnEscolherSom : TButton ;
     BtnTestarSom : TButton ;
     procedure CarregarItens ;
     procedure Validar ;
     procedure CriarCamposSom ;
     procedure BtnEscolherSomClick(Sender: TObject) ;
     procedure BtnTestarSomClick(Sender: TObject) ;
  public
     procedure lerParametros(nid :integer) ;
     procedure GravarParametro(nid :integer) ;
     procedure Abrir ;
  end;

Const item_painel = 'PAINEL_'  ;

var
  FrmConfiguracaoPainel: TFrmConfiguracaoPainel;



implementation
Uses IniFiles, unitGerenciadorDisplay, unitPainelSetor, unitPainelPedidos, unitSomPedido ;

{$R *.lfm}

{ TFrmConfiguracaoPainel }

procedure TFrmConfiguracaoPainel.Gravar(Sender: TObject);
var it : TPainelSetor ;
begin
  try
   //RGpainel.ItemIndex := ;
   Validar;
   it := TPainelSetor(RGpainel.Items.Objects[RGpainel.ItemIndex]) ;
   GravarParametro(it.ID);
   GerenciadorDisplay.ConfigurarPainel(it)  ;
   //GerenciadorDisplay.ConstruirPaineisSetores;
   //GerenciadorDisplay.CarregarContas;
  finally
  end;
end;

procedure TFrmConfiguracaoPainel.Change(Sender: TObject);
var PainelSetor : TPainelSetor ;
    i : integer ;
begin
   if RGpainel.ItemIndex > -1 then
     begin
        Validar;
        PainelSetor := TPainelSetor(RGpainel.Items.Objects[RGpainel.ItemIndex]) ;
        PainelSetor.Top     := Painel_Top.AsInteger ;
        PainelSetor.Left    := Painel_Left.AsInteger ;
        PainelSetor.Height  := Painel_Height.AsInteger  ;
        PainelSetor.Width   := Painel_Width.AsInteger ;

        PainelSetor.Cabecalho.Height         := Painel_AlturaCabecalho.AsInteger;
        PainelSetor.CabecalhoTexto.Font.Size := Painel_TamanhoFontCabecalho.AsInteger ;

        PainelSetor.GradedoPainel.AlturaCabecalho          := Grade_AlturaCabecalho.AsInteger ;
        PainelSetor.GradedoPainel.TamanhoFonteCabecalho    := Grade_FonteCabecalho.AsInteger ;
        PainelSetor.GradedoPainel.Colunas                  := Grade_NumeroColunas.AsInteger ;
        PainelSetor.GradedoPainel.Linhas                   := Grade_NumeroLinhas.AsInteger ;
        PainelSetor.GradedoPainel.AlinharPaineis;
        for i:= 0 to length(PainelSetor.GradedoPainel.ListPaineis)-1 do
         begin
           PainelSetor.GradedoPainel.ListPaineis[i].Corpo.Font.Size:=Grade_TamFont.AsInteger ;

         end;

     end;

end;

procedure TFrmConfiguracaoPainel.RGpainelSelectionChanged(Sender: TObject);
var it : TPainelSetor ;
begin
  it := TPainelSetor(RGpainel.Items.Objects[RGpainel.ItemIndex]) ;
  lerParametros(it.ID);
end;

procedure TFrmConfiguracaoPainel.SBSairClick(Sender: TObject);
begin
  Close ;
end;

procedure TFrmConfiguracaoPainel.FormShow(Sender: TObject);
begin
  CriarCamposSom;
  CarregarItens;
end;

procedure TFrmConfiguracaoPainel.CriarCamposSom;
var Lab : TLabel ;
begin
  if Assigned(EditSom) then Exit ;
  Lab := TLabel.Create(Self) ;
  Lab.Parent := Self ;
  Lab.Left := 192 ;
  Lab.Top := 228 ;
  Lab.Caption := 'Som novo pedido (vazio = pedido.wav):' ;
  EditSom := TEdit.Create(Self) ;
  EditSom.Parent := Self ;
  EditSom.Left := 192 ;
  EditSom.Top := 246 ;
  EditSom.Width := 230 ;
  EditSom.Height := 23 ;
  BtnEscolherSom := TButton.Create(Self) ;
  BtnEscolherSom.Parent := Self ;
  BtnEscolherSom.Left := 426 ;
  BtnEscolherSom.Top := 246 ;
  BtnEscolherSom.Width := 28 ;
  BtnEscolherSom.Height := 23 ;
  BtnEscolherSom.Caption := '...' ;
  BtnEscolherSom.OnClick := @BtnEscolherSomClick ;
  BtnTestarSom := TButton.Create(Self) ;
  BtnTestarSom.Parent := Self ;
  BtnTestarSom.Left := 458 ;
  BtnTestarSom.Top := 246 ;
  BtnTestarSom.Width := 56 ;
  BtnTestarSom.Height := 23 ;
  BtnTestarSom.Caption := 'Testar' ;
  BtnTestarSom.OnClick := @BtnTestarSomClick ;
  ChkSomAtivo := TCheckBox.Create(Self) ;
  ChkSomAtivo.Parent := Self ;
  ChkSomAtivo.Left := 518 ;
  ChkSomAtivo.Top := 249 ;
  ChkSomAtivo.Width := 60 ;
  ChkSomAtivo.Caption := 'Ativo' ;
  ChkSomAtivo.Checked := True ;
end;

procedure TFrmConfiguracaoPainel.BtnEscolherSomClick(Sender: TObject);
var Dlg : TOpenDialog ;
begin
  Dlg := TOpenDialog.Create(Self) ;
  try
    Dlg.Filter := 'Arquivos WAV|*.wav|Todos|*.*' ;
    Dlg.Title := 'Escolher som do novo pedido' ;
    if Dlg.Execute then
      EditSom.Text := Dlg.FileName ;
  finally
    Dlg.Free ;
  end;
end;

procedure TFrmConfiguracaoPainel.BtnTestarSomClick(Sender: TObject);
begin
  if Trim(EditSom.Text) <> '' then
    TocarArquivoSom(EditSom.Text)
  else
    TocarArquivoSom(ExtractFilePath(Application.ExeName) + 'pedido.wav') ;
end;

procedure TFrmConfiguracaoPainel.CarregarItens;
var i : integer ;
    it : TPainelSetor ;
begin
  try

  RGpainel.Items.Clear;
  for i:=0 to GerenciadorDisplay.listaDePaineisSetores.Count-1 do
   begin
     it := TPainelSetor(GerenciadorDisplay.listaDePaineisSetores.Objects[i]) ;
     RGpainel.Items.AddObject(it.DESCRICAO, TObject(it));
   end;

  finally
//      GerenciadorDisplay.Free;
  end;
end;

procedure TFrmConfiguracaoPainel.Validar;
begin
  if Painel_Top.AsInteger <= FrmPainelPedido.PanelPricipalTopo.Height then
    begin
       Painel_Top.AsInteger := FrmPainelPedido.PanelPricipalTopo.Height ;
    end;

end;

procedure TFrmConfiguracaoPainel.lerParametros(nid: integer);
var INI : TIniFile ;
    arq : string ;
    nitem : string ;
begin
  arq := ExtractFilePath(Application.ExeName)+'conf_anequim.ini' ;
  INI := TIniFile.Create(arq) ;
  nitem := item_painel+InttoStr(nid);
  try
    // ShowMessage(nitem);
     Painel_Top.AsInteger    := INI.ReadInteger(nitem, Painel_Top.Name, 1);
     Painel_Height.AsInteger := INI.ReadInteger(nitem, Painel_Height.Name, 300);
     Painel_Left.AsInteger   := INI.ReadInteger(nitem, Painel_Left.Name, 1);
     Painel_Width.AsInteger  := INI.ReadInteger(nitem, Painel_Width.Name, 500);
     Painel_TamanhoFontPainel.AsInteger:= INI.ReadInteger(nitem, Painel_TamanhoFontPainel.Name, 10);
     Painel_AlturaCabecalho.AsInteger:= INI.ReadInteger(nitem, Painel_AlturaCabecalho.Name, 50);
     Painel_TamanhoFontCabecalho.AsInteger:= INI.ReadInteger(nitem, Painel_TamanhoFontCabecalho.Name, 10);

     Grade_AlturaCabecalho.AsInteger  :=  INI.ReadInteger(nitem, Grade_AlturaCabecalho.Name, 40);
     Grade_FonteCabecalho.AsInteger  :=  INI.ReadInteger(nitem, Grade_FonteCabecalho.Name, 20);
     Grade_NumeroColunas.AsInteger  :=  INI.ReadInteger(nitem, Grade_NumeroColunas.Name, 5);
     Grade_NumeroLinhas.AsInteger  :=  INI.ReadInteger(nitem, Grade_NumeroLinhas.Name, 2);
     Grade_TamFont.AsInteger       :=  INI.ReadInteger(nitem, Grade_TamFont.Name, 20);
     if Assigned(EditSom) then
       EditSom.Text := INI.ReadString(nitem, 'SomNovoPedido', '');
     if Assigned(ChkSomAtivo) then
       ChkSomAtivo.Checked := INI.ReadInteger(nitem, 'SomAtivo', 1) <> 0;

  finally
    INI.Free;
  end;

end;

procedure TFrmConfiguracaoPainel.GravarParametro(nid: integer);
var INI : TIniFile ;
    arq : string ;
    nitem : string ;
begin
  arq := ExtractFilePath(Application.ExeName)+'conf_anequim.ini' ;
  INI := TIniFile.Create(arq) ;
  nitem := item_painel+InttoStr(nid);
  try
    INI.WriteInteger(nitem, Painel_Top.Name, Painel_Top.AsInteger);
    INI.WriteInteger(nitem, Painel_Height.Name, Painel_Height.AsInteger);
    INI.WriteInteger(nitem, Painel_Left.Name, Painel_Left.AsInteger);
    INI.WriteInteger(nitem, Painel_Width.Name, Painel_Width.AsInteger);
    INI.WriteInteger(nitem, Painel_TamanhoFontPainel.Name, Painel_TamanhoFontPainel.AsInteger);
    INI.WriteInteger(nitem, Painel_AlturaCabecalho.Name, Painel_AlturaCabecalho.AsInteger);
    INI.WriteInteger(nitem, Painel_TamanhoFontCabecalho.Name, Painel_TamanhoFontCabecalho.AsInteger);

    INI.WriteInteger(nitem, Grade_AlturaCabecalho.Name, Grade_AlturaCabecalho.AsInteger);
    INI.WriteInteger(nitem, Grade_FonteCabecalho.Name, Grade_FonteCabecalho.AsInteger);
    INI.WriteInteger(nitem, Grade_NumeroColunas.Name, Grade_NumeroColunas.AsInteger);
    INI.WriteInteger(nitem, Grade_NumeroLinhas.Name, Grade_NumeroLinhas.AsInteger);
    INI.WriteInteger(nitem, Grade_TamFont.Name, Grade_TamFont.AsInteger);
    if Assigned(EditSom) then
      INI.WriteString(nitem, 'SomNovoPedido', EditSom.Text);
    if Assigned(ChkSomAtivo) then
      INI.WriteInteger(nitem, 'SomAtivo', Ord(ChkSomAtivo.Checked));

  finally
    INI.Free;
  end;

end;

procedure TFrmConfiguracaoPainel.Abrir;
begin
  ShowModal ;
end;

end.


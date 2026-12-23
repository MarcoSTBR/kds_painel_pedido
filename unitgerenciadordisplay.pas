unit unitGerenciadorDisplay;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, unitPaineldaGrade,
  unitPaineldaGradeCabecalho, Controls, unitPedidoConta, unitPainelSetor ;
  type

    { TGerenciadorDisplay }

    TGerenciadorDisplay = class
     private
      countSair  : integer ;
      conf_terminal_id : integer ;
      FKeyDown   : TKeyEvent ;
      procedure setConfTerminal ;
      function getFiltro : TJSONArray ;
      function getPainel(id : integer): TJSONObject ;
      function getFiltroPedidos(CONTA_PEDIDO_PAINEL_id :integer): TJSONArray ;
      function getFiltroPedidosItens(CONTA_PEDIDO_PAINEL_id :integer): TJSONArray ;
      procedure DelSair ;
      {
      procedure setKey ;
      procedure BotaoEntrar(Sender: TObject) ;
      procedure BotaoSair(Sender: TObject) ;
      }
      function getTerminal : string ;
      procedure PainelDblClick(Sender: TObject);
     public
      listaDePaineisSetores : TStringList ;
      Constructor Create;
      procedure ConstruirPaineisSetores ;
      procedure CarregarContas ; overload ;
      procedure CarregarContas(PainelSetor : TPainelSetor) ; overload ;
      procedure DescarregarContas ; OVERLOAD ;
      procedure DescarregarContas(nI_painel : integer) ; OVERLOAD ;
      procedure Configuracao ;
      procedure Refresh ;
      procedure Anterior ;
      procedure Posterior ;
      procedure AddItemDisplay(Painel : TObject) ;
      procedure TimerCabecalho(Obj : TObject) ;
      function getDiferencaData(Di, Df : TDateTime) :integer ;
      procedure onPedidoConta(PedidoConta : TPedidoConta);
      procedure ConfigurarPainel(PainelSetor : TPainelSetor) ;
      function getPainelSetor(nId : integer) : TPainelSetor ;
     published
      property OnKeyDown   : TKeyEvent  read FKeyDown write FKeyDown ;
    end;

var     GerenciadorDisplay : TGerenciadorDisplay ;

implementation
Uses Graphics, Dialogs, unitPainelPedidos ,
  unitSetor_PainelDao, unitConta_Pedido_PainelDao, unitConta_Pedido_Painel_ItemDao,
  unitPedidoContaItem, unitPaineldaGradeCorpo, DateUtils, unitSetor_Painel_GrupoDao,
  Windows, unitfrmbaixapedido, utilSet, unitConfTerminalDao, IniFiles, unitSomPedido,
  unitFrmConfiguracaoPainel, unitDao;


{ TGerenciadorDisplay }

constructor TGerenciadorDisplay.Create;
begin
  countSair := 0 ;
  listaDePaineisSetores := TStringList.Create ;
end;

procedure TGerenciadorDisplay.ConstruirPaineisSetores;
var i : integer ;
   jaar : TJSONData ;
   PainelSetor : TPainelSetor ;
   vtop, margem: integer ;
begin
   //setKey ;
   setConfTerminal;
   jaar := getFiltro ;
   try
     listaDePaineisSetores.Clear;
     for i:=0 to jaar.Count-1 do
      begin
        PainelSetor               := TPainelSetor.Create(FrmPainelPedido) ;
        PainelSetor.Parent        := FrmPainelPedido ;
        PainelSetor.ID            := jaar.Items[i].FindPath('ID').AsInteger ;
        PainelSetor.DESCRICAO     := jaar.Items[i].FindPath('DESCRICAO').AsString ;
        PainelSetor.TEMPO_CRITICO := jaar.Items[i].FindPath('TEMPO_CRITICO').AsInteger ;
        PainelSetor.TEMPO_MAX     := jaar.Items[i].FindPath('TEMPO_MAX').AsInteger ;
        ConfigurarPainel(PainelSetor) ;

        PainelSetor.GradedoPainel.AddItemDisplay              := @AddItemDisplay;
        PainelSetor.GradedoPainel.onTimerCabecalhoPedidoConta := @TimerCabecalho;
        PainelSetor.GradedoPainel.onPedidoContaClick          := @onPedidoConta;
       // PainelSetor.onPaginacao                 := @onPaginacao;
        //PainelSetor.GradedoPainel.Linhas := i + 1;


        listaDePaineisSetores.AddObject(jaar.Items[i].FindPath('ID').AsString, TObject(PainelSetor)) ;
      end;
   finally
      jaar.Free;
   end;
end;


procedure TGerenciadorDisplay.ConfigurarPainel(PainelSetor: TPainelSetor);
var i : integer ;
     pg : TPaineldaGrade ;
begin
  with FrmConfiguracaoPainel do
   begin
    lerParametros(PainelSetor.ID);
    PainelSetor.OnDblClick := @PainelDblClick ;
    PainelSetor.Cabecalho.OnDblClick:=@PainelDblClick ;
    PainelSetor.CabecalhoTexto.OnDblClick:=@PainelDblClick ;
    PainelSetor.Top     := Painel_Top.AsInteger ;
    PainelSetor.Left    := Painel_Left.AsInteger ;
    PainelSetor.Height  := Painel_Height.AsInteger  ;
    PainelSetor.Width   := Painel_Width.AsInteger ;

    PainelSetor.Cabecalho.Height         := Painel_AlturaCabecalho.AsInteger;
    PainelSetor.CabecalhoTexto.Font.Size := Painel_TamanhoFontCabecalho.AsInteger ;
    PainelSetor.Controler.Font.Size      := Painel_TamanhoFontPainel.AsInteger ;

    PainelSetor.GradedoPainel.AlturaCabecalho          := Grade_AlturaCabecalho.AsInteger ;
    PainelSetor.GradedoPainel.TamanhoFonteCabecalho    := Grade_FonteCabecalho.AsInteger ;
    PainelSetor.GradedoPainel.Colunas                  := Grade_NumeroColunas.AsInteger ;
    PainelSetor.GradedoPainel.Linhas                   := Grade_NumeroLinhas.AsInteger ;


    for i:=0 to length(PainelSetor.GradedoPainel.ListPaineis)-1 do
     begin
      pg := PainelSetor.GradedoPainel.ListPaineis[i] ;
      pg.Corpo.Font.Size:= Grade_TamFont.AsInteger ;
    //  ShowMessage(pg.Corpo.Font);
     end;

   // PainelSetor.GradedoPainel.AlturaCabecalho:=

//    FColunas             : integer ;
//    FLinhas              : integer ;
//    FMargem              : integer ;
//    FEspacamento         : integer ;
    // end;


    PainelSetor.GradedoPainel.AlinharPaineis;

   end;

end;

function TGerenciadorDisplay.getPainelSetor(nId: integer): TPainelSetor;
var i : integer ;
begin
  for i:=0 to listaDePaineisSetores.Count-1 do
     if TPainelSetor(listaDePaineisSetores.Objects[i]).ID = nid then
       result := TPainelSetor(listaDePaineisSetores.Objects[i])
end;


procedure TGerenciadorDisplay.CarregarContas;
var i : integer ;
    PainelSetor : TPainelSetor ;
begin

  // DescarregarContas;
   for i:=0 to listaDePaineisSetores.Count-1 do
    begin
        PainelSetor := TPainelSetor(listaDePaineisSetores.Objects[i]) ;
        CarregarContas(PainelSetor) ;
    end;
end;

procedure TGerenciadorDisplay.CarregarContas(PainelSetor: TPainelSetor);
var y, z, indice : integer ;
    Jaar, JaarIt : TJSONArray ;
    PedidoConta : TPedidoConta ;
    IdsAtuais : TStringList ;
    mudou : boolean ;
    novoPedido : boolean ;
begin
  mudou := false ;
  novoPedido := false ;
  Jaar := getFiltroPedidos(PainelSetor.ID) ;
  IdsAtuais := TStringList.Create ;
  try
    // 1) tira da tela os pedidos que nao estao mais pendentes no banco
    //    (baixados em outro terminal, cancelados, etc.)
    for y:=0 to Jaar.Count-1 do
      IdsAtuais.Add(Jaar.Items[y].FindPath('ID').AsString) ;

    for y:=PainelSetor.CONTAS.Count-1 downto 0 do
      if IdsAtuais.IndexOf(PainelSetor.CONTAS[y]) = -1 then
       begin
         TPedidoConta(PainelSetor.CONTAS.Objects[y]).Free ;
         PainelSetor.CONTAS.Delete(y) ;
         mudou := true ;
       end;

    // 2) inclui os pedidos novos
    for y:=0 to Jaar.Count-1 do
     begin
       indice := PainelSetor.CONTAS.IndexOf(Jaar.Items[y].FindPath('ID').AsString) ;
       if indice = -1 then
        begin
          PedidoConta := TPedidoConta.Create(Jaar.Items[y]);
          try
            JaarIt := getFiltroPedidosItens(PedidoConta.ID) ;
            try
              for z:=0 to JaarIt.Count-1 do
                PedidoConta.ITENS.AddObject(inttostr(z),Tobject(TPedidoContaItem.Create(JaarIt.Items[z])));
            finally
              JaarIt.Free ;
            end;
            PainelSetor.CONTAS.AddObject(Jaar.Items[y].FindPath('ID').AsString,TObject(PedidoConta));
          except
            PedidoConta.Free ;
            raise ;
          end;
          mudou := true ;
          novoPedido := true ;
        end;
     end;

    // som do pedido novo, sem tocar na primeira carga do painel
    if novoPedido and PainelSetor.Carregado then
      TocarSomPainel(PainelSetor.ID) ;

    // 3) so redesenha se algo mudou (ou na primeira carga)
    if mudou or (not PainelSetor.Carregado) then
     begin
       PainelSetor.Display() ;
       PainelSetor.Carregado := true ;
     end;
  finally
    IdsAtuais.Free ;
    Jaar.Free ;
  end;
end;

procedure TGerenciadorDisplay.DescarregarContas;
var i : integer ;
begin
   for i:=0 to listaDePaineisSetores.Count-1 do
    begin
      TPainelSetor(listaDePaineisSetores.Objects[i]).CONTAS.Clear ;
    end;
end;

procedure TGerenciadorDisplay.DescarregarContas(nI_painel: integer);
var i : integer ;
begin
   for i:=0 to listaDePaineisSetores.Count-1 do
    begin
     if nI_painel = TPainelSetor(listaDePaineisSetores.Objects[i]).ID then
       TPainelSetor(listaDePaineisSetores.Objects[i]).CONTAS.Clear ;
    end;
end;

procedure TGerenciadorDisplay.Configuracao;
begin
   FrmConfiguracaoPainel.abrir;
end;

procedure TGerenciadorDisplay.Refresh;
var i : integer ;
begin
   for i:=0 to listaDePaineisSetores.Count-1 do
    begin
      TPainelSetor(listaDePaineisSetores.Objects[i]).GradedoPainel.AlinharPaineis;
    end;
end;

procedure TGerenciadorDisplay.Anterior;
var i : integer ;
begin
   for i:=0 to listaDePaineisSetores.Count-1 do
    begin
      TPainelSetor(listaDePaineisSetores.Objects[i]).GradedoPainel.PaginaAnterior;
    end;
end;

procedure TGerenciadorDisplay.Posterior;
var i : integer ;
begin
   for i:=0 to listaDePaineisSetores.Count-1 do
    begin
      TPainelSetor(listaDePaineisSetores.Objects[i]).GradedoPainel.PaginaPosterior;
    end;
end;

procedure TGerenciadorDisplay.AddItemDisplay(Painel: TObject);
var i:integer ;
    Conta : TPedidoConta ;
    It : TPedidoContaItem ;
    Aux1, Aux2, Txt : string ;
begin
  Conta := TPaineldaGrade(Painel).PedidoConta ;
  with TPaineldaGrade(Painel).Cabecalho do
   begin
     Caption:='';
   //  LabelConta.Font.Size:= 15;
     LabelConta.Caption := Conta.PEDIDO+' | '+Conta.GARCON;
    // LabelData.Caption  := FormatDateTime('DDD HH:NN:SS', Conta.DATA);
     LabelData.Alignment:= taCenter ;
     Data               := Conta.DATA;
   end;
  with TPaineldaGrade(Painel).Corpo do
   begin
    TPaineldaGrade(Painel).Corpo.Color           := clWhite;
    TPaineldaGrade(Painel).Corpo.StaticText.Color:= clWhite;
    TPaineldaGrade(Painel).Corpo.Font.Color      := clBlack;
    TPaineldaGrade(Painel).Corpo.Font.Style      := [fsBold] ;
    Txt := '' ;
    for i:=0 to conta.ITENS.Count-1 do
     begin
        It   := TPedidoContaItem(conta.ITENS.Objects[i]) ;
        Aux1 := Copy(' '+FormatFloat('#0.###',It.QUANTIDADE)+' '+It.PRODUTO,1,40);
        Aux2 := Copy(It.OBS,1,40);
        IF LENGTH(Txt) = 0 THEN
            Txt  :=  Aux1
         ELSE
          Txt  :=  Txt + #13 + Aux1  ;
        if length(Trim(Aux2)) > 0 then
          Txt  :=  Txt + #13 +'Obs: '+ Aux2 ;
     end;
    Texto := Txt ;
   end;
end;

procedure TGerenciadorDisplay.TimerCabecalho(Obj: TObject);
var  cab : TPaineldaGradeCabecalho ;
    count : integer ;
    minuto : integer ;
    hora : integer ;
    cLeft, cTop : Integer ;
    aux, aux2, aux3, aux4 : string ;
begin
   cab := TPaineldaGradeCabecalho(Obj) ;
  // cab.Shape.Brush.Color:= clGreen  ;
   count  :=  getDiferencaData(cab.DATA, now) ;
   aux    :=  FormatDateTime('DDD HH:NN', cab.DATA) ;
   hora := 0 ;
   if count > 60 then
     begin
        hora   := count div 60 ;
        minuto := count mod 60 ;
        aux2   := FormatFloat('#00',hora) ;
        aux3   := 'h' ;
     end else begin
        minuto := count;
        aux2   := FormatFloat('#00',count) ;
        aux3   := 'm' ;
     end;

    cab.LabelData.Caption  := aux  +'  '+ aux2 + ' ' + aux3 ;
  // ' '+FormatFloat('00', cab.LimiteCritico)+'-'+FormatFloat('00', cab.LimiteMax)+'Min' ;

 //  inttostr(count);
   aux4 := aux2 + ' ' + aux3 ;
   cab.Shape.Font.Size := cab.LabelConta.Font.Size ;
   cLeft := 5 ; //(cab.Shape.ClientWidth div 2) - (length(aux4) div 2)  ;
   cTop  := (cab.Shape.Height div 4);// - (cab.Shape.Font.Height div 2)  ;

   if (count <= cab.LimiteCritico) then
    begin
       cab.Shape.Brush.Color := clGreen ;
       cab.Shape.Font.Color  := clWhite;
    end else
   if (count > cab.LimiteCritico) and (count <= cab.LimiteMax) then
     begin
       cab.Shape.Brush.Color:= clYellow ;
       cab.Shape.Font.Color := clBlack;
     end else begin
      cab.Shape.Brush.Color:= clRed ;
      cab.Shape.Font.Color := clWhite;
     end;
   with cab.Shape do
    begin
 //      Canvas.Brush.Style := bsClear;
 //      Canvas.TextOut(cLeft,cTop, aux4);
    end;

end;

function TGerenciadorDisplay.getDiferencaData(Di, Df: TDateTime): integer;
begin
 result := MinutesBetween(Di,Df);
end;

procedure TGerenciadorDisplay.onPedidoConta(PedidoConta: TPedidoConta);
var ps : TPainelSetor ;
begin
  with FrmPainelPedido do
   begin
     Timer1.Enabled:=false;
     try
      ps  := getPainelSetor(PedidoConta.SETOR_PAINEL_ID) ;
      frmbaixapedido.Abrir(ps,  PedidoConta) ;
      ps.Display();
     finally
         Timer1.Enabled:=True;
     end;
   end;
end;


procedure TGerenciadorDisplay.DelSair;
begin
  inc(countSair) ;
  if countSair >= 10 then
    FrmPainelPedido.Sair ;
end;
{
procedure TGerenciadorDisplay.setKey;
begin
  with FrmPainelPedido do
   begin
     BAnterior.OnKeyDown   := @AnteriorPinelKeyDown;
     BPosterior.OnKeyDown  := @PosteriorPinelKeyDown;

     BAnterior.OnEnter   := @BotaoEntrar;
     BAnterior.OnEnter   := @BotaoEntrar;

     BPosterior.OnExit   := @BotaoSair;
     BPosterior.OnExit   := @BotaoSair;
   end;
end;

procedure TGerenciadorDisplay.BotaoEntrar(Sender: TObject);
begin
  with FrmPainelPedido do
   begin
    PanelTopo.Color := clGray;
    //PanelTopo. SetFocus(True);
   end;
end;

procedure TGerenciadorDisplay.BotaoSair(Sender: TObject);
begin
  with FrmPainelPedido do
   begin
     PanelTopo.Color := FrmPainelPedido.Color;
   end;
end;
}

function TGerenciadorDisplay.getTerminal: string;
var INI : TIniFile ;
begin
  INI := TIniFile.Create('conf_anequim.ini');
  try
     result := INI.ReadString('Painel', 'Terminal', '5');
  finally
     INI.Free;
  end;

end;

procedure TGerenciadorDisplay.PainelDblClick(Sender: TObject);
begin
  with FrmPainelPedido do
   begin
     Timer1.Enabled:=false;
     try
      FrmConfiguracaoPainel.Abrir;
     finally
      Timer1.Enabled:=true;
     end;
   end;
end;

procedure TGerenciadorDisplay.setConfTerminal;
begin
  conf_terminal_id := strToInt(getTerminal) ;
end;

function TGerenciadorDisplay.getFiltro: TJSONArray;
var jaar, retorno : TJSONArray ;
    L : TStringList ;
    indice : string ;
    i, x : integer ;
    Setor_Painel_GrupoDao : TSetor_Painel_GrupoDao ;
    DaoFilters : TDaoFilters ;
begin
  L := TStringList.Create ;
  DaoFilters := TDaoFilters.Create ;
  Setor_Painel_GrupoDao := TSetor_Painel_GrupoDao.Create ;
  try
     //  VERIFICAR ESSE FILTRO

//    DaoFilters.add('CONF_TERMINAL_ID', '=', conf_terminal_id);
    jaar    := Setor_Painel_GrupoDao.Consultar(DaoFilters, 'id');
    retorno := TJSONArray.Create ;
   // showmessage(jaar.AsJSON) ;
    for i:=0 to jaar.Count-1 do
     begin
//        showmessage(jaar.AsJSON) ;
       indice := jaar[i].FindPath('SETOR_PAINEL_ID').AsString;
       x := L.IndexOf(indice);
       if x = -1 then
         begin
            retorno.Add(getPainel(jaar[i].FindPath('SETOR_PAINEL_ID').AsInteger));
            L.Add(indice);
         end;
     end;
  finally
     DaoFilters.Free;
     jaar.Free;
     Result := retorno ;
     L.Free;
     Setor_Painel_GrupoDao.Free;
  end;
end;

function TGerenciadorDisplay.getPainel(id: integer): TJSONObject;
begin
  result := Setor_PainelDao.get(inttostr(id)) ;
end;

function TGerenciadorDisplay.getFiltroPedidos(CONTA_PEDIDO_PAINEL_id :integer): TJSONArray;
var DaoFilters : TDaoFilters ;
    Conta_Pedido_PainelDao : TConta_Pedido_PainelDao ;
begin
  DaoFilters := TDaoFilters.Create ;
  Conta_Pedido_PainelDao := TConta_Pedido_PainelDao.Create ;
  try
   DaoFilters.add('SETOR_PAINEL_ID', '=', CONTA_PEDIDO_PAINEL_id);
   DaoFilters.add('STATUS', '=', 1);
   result  := Conta_Pedido_PainelDao.Consultar(DaoFilters, 'id');
  finally
     DaoFilters.Free;
     Conta_Pedido_PainelDao.Free;
  end;
end;

function TGerenciadorDisplay.getFiltroPedidosItens(
  CONTA_PEDIDO_PAINEL_id: integer): TJSONArray;
var DaoFilters : TDaoFilters ;
    Conta_Pedido_Painel_ItemDao : TConta_Pedido_Painel_ItemDao;
begin
  DaoFilters := TDaoFilters.Create ;
  Conta_Pedido_Painel_ItemDao := TConta_Pedido_Painel_ItemDao.Create;
  try
//  filter  := TJSONArray.Create ; filter.Add('STATUS'); filter.Add('='); filter.Add('1'); filters.Add(filter);
   DaoFilters.add('CONTA_PEDIDO_PAINEL_ID', '=', CONTA_PEDIDO_PAINEL_id);
   result  := Conta_Pedido_Painel_ItemDao.Consultar(DaoFilters, 'id');
  finally
    DaoFilters.Free;
    Conta_Pedido_Painel_ItemDao.Free;
  end;

end;

{
initialization
//  GerenciadorDisplay := TGerenciadorDisplay.Create ;

finalization
//  GerenciadorDisplay.Free;
}

end.



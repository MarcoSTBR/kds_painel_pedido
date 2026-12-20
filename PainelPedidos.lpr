program PainelPedidos;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, rxnew, unitPainelPedidos, unitGerenciadorDisplay, unitIpainelSetor,
  unitICoordenadas, unitIGerenciadorDisplay, unitIControlePainelSetor,
  unitPainelSetor, unitPedidoConta, unitGradedoPainel, unitPaineldaGrade,
  unitPaineldaGradeCabecalho, unitPedidoContaItem, unitEventosPainel,
  unitPaineldaGradeCorpo, unitfrmbaixapedido, utilSet,
  unitFrmConfiguracaoPainel, unitFrmBaixar, unitCampoDao, unitDao,
  unitDataSetJSonST, unitIdao, unitSetor_PainelDao,
  unitConta_Pedido_PainelDao, unitConta_Pedido_Painel_ItemDao,
  unitSetor_Painel_GrupoDao, unitDM;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TFrmPainelPedido, FrmPainelPedido);
  Application.CreateForm(TDM, DM);
  Application.CreateForm(TFrmBaixaPedido, FrmBaixaPedido);
  Application.CreateForm(TFrmBaixar, FrmBaixar);
  Application.CreateForm(TFrmConfiguracaoPainel, FrmConfiguracaoPainel);
  Application.Run;
end.


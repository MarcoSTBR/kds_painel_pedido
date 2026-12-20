unit unitfrmbaixapedido;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  RichMemo, unitPedidoConta, unitPainelSetor, unitConta_Pedido_PainelDao;

type

  { TFrmBaixaPedido }

  TFrmBaixaPedido = class(TForm)
    Label1: TLabel;
    RichMemo1: TMemo;
    PConfirmar: TPanel;
    PSair: TPanel;
    procedure FormShow(Sender: TObject);
    procedure PConfirmarClick(Sender: TObject);
    procedure PSairClick(Sender: TObject);
    procedure RichMemo1KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
     PedidoConta: TPedidoConta  ;
     PainelSetor: TPainelSetor ;
     Conta_Pedido_PainelDao : TConta_Pedido_PainelDao ;
     procedure Display ;
     procedure Confirmar ;
  public
     procedure Abrir(nPainelSetor: TPainelSetor ; nPedidoConta: TPedidoConta) ;

  end;

var
  FrmBaixaPedido: TFrmBaixaPedido;

implementation
Uses Windows, unitPedidoContaItem, fpjson,  unitFrmBaixar ;

{$R *.lfm}

{ TFrmBaixaPedido }

procedure TFrmBaixaPedido.RichMemo1KeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
    if (Key = VK_RETURN) then
      begin
        //if  Application.MessageBox('Deseja Dar Baixa?', 'Atenção', MB_YESNO) = IDYES then
        if  FrmBaixar.Mensagem('Deseja Dar Baixa?') = 1 then
          Confirmar
         else close ;
      end;
    if (Key = VK_1) or (Key = VK_NUMPAD1) then
      Confirmar ;
    if (Key = VK_2) or (Key = VK_NUMPAD2) or (Key = VK_ESCAPE) or (Key = VK_BACK) then
      close ;
end;

procedure TFrmBaixaPedido.FormShow(Sender: TObject);
begin
  Display;
end;

procedure TFrmBaixaPedido.PConfirmarClick(Sender: TObject);
begin
  Confirmar ;
end;

procedure TFrmBaixaPedido.PSairClick(Sender: TObject);
begin
  CLOSE ;
end;

procedure TFrmBaixaPedido.Display;
var i:integer ;
    aux : string ;
    it : TPedidoContaItem ;
begin
  RichMemo1.Clear;
  RichMemo1.SetFocus;
  Label1.Caption := PedidoConta.PEDIDO +' | ' + PedidoConta.GARCON ;
  for i:=0 to PedidoConta.ITENS.Count-1 do
   begin
     it := TPedidoContaItem(PedidoConta.ITENS.Objects[i]) ;
     aux :=  '- '+FormatFloat('#0.###', it.QUANTIDADE)+' '+it.PRODUTO ;
     RichMemo1.Lines.Add(tRIM(aux));
     if Length(IT.OBS) > 0 then
       RichMemo1.Lines.Add(tRIM(it.OBS));
   end;

end;

procedure TFrmBaixaPedido.Confirmar;
var J : TJSONData ;
    i : integer ;

begin
  J := PedidoConta.getJSON_BAIXA ;
  Conta_Pedido_PainelDao := TConta_Pedido_PainelDao.Create;
  try
    Conta_Pedido_PainelDao.alterar(IntToStr(PedidoConta.ID), J);
    for i:=0 to PainelSetor.CONTAS.Count-1 do
     begin

      // showmessage('TPedidoConta(Objects[i]).ID  '+IntToStr(TPedidoConta(PainelSetor.CONTAS.Objects[i]).ID)+#13+
      //             'PedidoConta.ID '+IntToStr(PedidoConta.ID)) ;
       if TPedidoConta(PainelSetor.CONTAS.Objects[i]).ID = PedidoConta.ID then
         begin
             TPedidoConta(PainelSetor.CONTAS.Objects[i]).Free;
             PainelSetor.CONTAS.Delete(i);
             break ;
         end;
     end;
  finally
      J.Free;
      Conta_Pedido_PainelDao.Free;
      Close ;
  end;
end;

procedure TFrmBaixaPedido.Abrir(nPainelSetor: TPainelSetor;
  nPedidoConta: TPedidoConta);
begin
  with FrmBaixaPedido do
   begin
     PainelSetor := nPainelSetor;
     PedidoConta := nPedidoConta;
     ShowModal;
   end;
end;

end.


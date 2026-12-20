unit unitDM;

{$mode delphi}

interface

uses
  Classes, SysUtils, ZConnection, ZDataset;

type

  { TDM }

  TDM = class(TDataModule)
    ZConnection1: TZConnection;
    ZConnectionP: TZConnection;
    ZQContaPedido_Painel: TZQuery;
    ZQContaPedido_Painel_Item: TZQuery;
    ZQImpressora: TZQuery;
    ZQSetor_PainelDao: TZQuery;
    ZQSetor_Painel_Ambiente: TZQuery;
    ZQSetor_Imp_Terminal: TZQuery;
    ZQSetor_Imp_Itens: TZQuery;
    ZQSetor_painel: TZQuery;
    ZQSetor_Painel_Grupo: TZQuery;
    ZQSetor_Imp_Ambiente: TZQuery;
    ZQConta_Pedido_Remoto: TZQuery;
    ZQSetor_imp: TZQuery;
    ZQuery1: TZQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
     procedure loadParametros ; overload ;
  public
     function getTZQuery(Nome : string) : TZQuery ;
     procedure Reconectar ;
//    function QueryNew : TZQuery ;
//     procedure DeletaQuery(q : TZQuery) ;
  end;

var
  DM: TDM;

implementation
uses Forms, IniFiles, Dialogs, ZCompatibility, ZDbcIntfs ;

{$R *.lfm}

{ TDM }

procedure TDM.DataModuleCreate(Sender: TObject);
begin
  loadParametros ;
end;

procedure TDM.DataModuleDestroy(Sender: TObject);
begin
  ZConnectionP.Disconnect;
end;

procedure TDM.loadParametros;
var INI : TIniFile ;
    DB, ARQ : STRING ;
begin
  ARQ := ExtractFilePath(Application.ExeName)+'conf_anequim.ini' ;
  INI := TIniFile.Create(ARQ) ;
 // showmessage(ARQ) ;
  TRY
   // ZConnectionP.A
   // WriteLn(ExtractFilePath(Application.ExeName)+'fbclient25.dll');
    DB := INI.ReadString('Conexao', 'Database', 'C:\set\dados\CONTACLIENTE.FDB');
 //   ZConnectionP.LibraryLocation := ExtractFilePath(Application.ExeName)+'fbclient25.dll';
    ZConnectionP.Database        := DB ;
    ZConnectionP.Connected:=true;
  finally
    INI.Free;
  end;
end;


function TDM.getTZQuery(Nome: string): TZQuery;
var i : integer ;
begin
   for i:=0 to ComponentCount-1 do
    begin
      if ( Components[i] is TZQuery ) then
       begin
         if TZQuery(Components[i]).Name = Nome then
          begin
            Result := TZQuery(Components[i]) ;
            exit ;
          end;
       end;
    end;
   raise Exception.Create('TZQuery '+Nome+' não encontrado!');
end;


procedure TDM.Reconectar;
begin
  try
    ZConnectionP.Disconnect;
  except
    // a conexao pode ja estar invalida; ignora e tenta conectar de novo
  end;
  ZConnectionP.Connected := True;
end;


end.


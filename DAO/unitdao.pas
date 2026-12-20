unit unitDao;

{$mode delphi}

interface

uses
  Classes, SysUtils, unitIdao, ZDataset, fpjson, db, unitDataSetJSonST, unitCampoDao ;
  type

    TypeIndex = (t_normal, t_max, t_sequence, t_uuid) ;

    { TDao }

    { TDaoFilters }

    TDaoFilters = Class
      private
        jaa : TJSONArray;
      public
        constructor Create ;
        destructor destroy ; override ;
        function getJson : TJSONData;
        procedure clear ;
        procedure add(campo, operador : String ; valor : String) ; overload ;
        procedure add(campo, operador : String ; valor : integer) ; overload ;
        procedure add(campo, operador : String ; valor : double) ; overload ;
        procedure add(campo, operador : String ; data : TdateTime) ; overload ;
    end;

    TDao = class(TInterfacedObject , IDao)
      function getTabela : string ; virtual ; abstract ;
      function getIndex : string ; virtual ; abstract ;
      function getTipoIndex : TypeIndex ; virtual ; abstract ;
      function getQueryName : string ; virtual ;  abstract ;
      function Consultar(filter : TJSONData ; order : string) : TJSONArray ; overload ;
      function Consultar(filter : TDaoFilters ; order : string) : TJSONArray ; overload ;
      function incluir(data : TJSONData) : TJSONData ;
      function getUUID(uuid : string) : TJSONData ;
      function alterar(id : string ; data : TJSONData) : TJSONObject ;
      procedure deletar(id : string) ; overload ;
      procedure deletar(filter : TJSONData) ; overload ;
      function get(id : string) : TJSONObject ;
      Constructor Create ;
      Destructor destroy; override;
      procedure addCampos(Coluna : string; Tipo : TFieldType; Tamanho : integer; Primario: boolean;SeNulo : boolean) ;
    protected
      function getDataSet : TDataSet ;
    private
      FNumeroRegistro : integer ;
      ListCampos : array of TCamposDao ;
      DataSetJSonST : TDataSetJSonST ;
      function getQuery : TZQuery ;
      function getProximoID : string ;
    published
      property NumeroRegistro : integer read FNumeroRegistro write FNumeroRegistro ;
    end;

implementation
uses dialogs, unitDM;

{ TDaoFilters }

constructor TDaoFilters.Create;
begin
  jaa := TJSONArray.Create ;
end;

destructor TDaoFilters.destroy;
begin
  FreeAndNil(jaa) ;
  inherited destroy;
end;

function TDaoFilters.getJson: TJSONData;
begin
//  showmessage('getJson jaa '+jaa.AsJSON);
  Result := jaa ;
end;

procedure TDaoFilters.clear;
begin
  FreeAndNil(jaa) ;
  jaa := TJSONArray.Create ;
end;

procedure TDaoFilters.add(campo, operador: String; valor: String);
var f : TJSONArray ;
begin
  f := TJSONArray.Create ;
  f.Add(campo);
  f.Add(operador);
  f.Add(valor);
  jaa.Add(f);
end;

procedure TDaoFilters.add(campo, operador: String; valor: integer);
var f : TJSONArray ;
begin
  f := TJSONArray.Create ;
  f.Add(campo);
  f.Add(operador);
  f.Add(valor);
  jaa.Add(f);
end;

procedure TDaoFilters.add(campo, operador: String; valor: double);
var f : TJSONArray ;
begin
  f := TJSONArray.Create ;
  f.Add(campo);
  f.Add(operador);
  f.Add(valor);
  jaa.Add(f);
end;

procedure TDaoFilters.add(campo, operador: String; data: TdateTime);
var f : TJSONArray ;

begin
  f := TJSONArray.Create ;
  f.Add(campo);
  f.Add(operador);
  f.Add(FormatDateTime('YYYY-MM-DD HH:NN:SS',data));
  jaa.Add(f);
end;

{ TDao }


function TDao.Consultar(filter: TDaoFilters; order: string): TJSONArray;
begin
 // showmessage('TDao.Consultar '+filter.getJson.AsJSON) ;
  result := Consultar(filter.getJson, order) ;
end;


function TDao.Consultar(filter: TJSONData; order: string): TJSONArray;
var itens : TJSONArray ;
    ZQ : TZQuery ;
    where, norder, operador, variavel : string ;
    i : integer ;
    sql : string ;
begin
  where := '' ;
  norder:= '' ;
//  ShowMessage(filter.AsJSON);

  if (filter.Count > 0) then
   begin
     where := ' WHERE ' ;
     for i:=0 to filter.Count-1 do
      begin
       variavel := StringReplace(filter.Items[i].Items[2].AsString, '"', '''', [rfReplaceAll]);
        if UpperCase(filter.Items[i].Items[1].AsString) = 'IN' then
         begin
          variavel := StringReplace(filter.Items[i].Items[2].AsString, '''', '', [rfReplaceAll]);
         end else begin
           if filter.Items[i].Items[2] is TJSONNumber then
             variavel := filter.Items[i].Items[2].AsJSON
           else begin
             if variavel[1] <> '''' then  variavel := '''' + variavel ;
             if variavel[Length(variavel)] <> '''' then  variavel := variavel+'''' ;
           end;
         end;

        operador := StringReplace(filter.Items[i].Items[1].AsString, '"', '''', [rfReplaceAll]);

        if i = 0 then
          begin
             where := where + '(' + filter.Items[i].Items[0].AsString+' '+operador+' '+variavel+') '
          end else begin
            where := where + ' AND ('+filter.Items[i].Items[0].AsString+' '+operador+' '+variavel+') ' ;
          end;
      end;
   end;
  if (length(order) > 0 ) then
        norder:= ' ORDER BY '+ order ;

  if FNumeroRegistro > 0 then
    sql := 'SELECT FIRST '+IntToStr(FNumeroRegistro)+' * FROM '+getTabela+
                              ' '+where+' '+norder
   else
     sql := 'SELECT * FROM '+getTabela+' '+where+' '+norder  ;


  FNumeroRegistro := 0 ;

  //ShowMessage(sql);
  with DM do
   begin
    // WriteLn(sql);
    // reConnect;
     if not ZConnectionP.Connected then ZConnectionP.Connected := true ;
     ZQ := getQuery ;
     if ZQ.Active then
       ZQ.Close;
     ZQ.SQL.Text:= sql;
     ZQ.Open;
     try
       if not ZQ.EOF then
         itens := DataSetJSonST.DataSetToJSONArray(ZQ)
        else itens := TJSONArray.Create ;
     finally
       ZQ.Close;
     end;
   end;
  //ShowMessage(itens.AsJSON);

  result := itens ;
end;


function TDao.incluir(data: TJSONData): TJSONData;
var
    ZQ : TZQuery ;
    i : integer ;
    insert, valores, campo, vcampo : string ;
    lcampo : TCamposDao ;
    cmp : TJSONData;
    aspas, proxid, vIndex, uuid : string ;
begin
  insert := '' ;
  valores:= '' ;
  aspas  := '''' ;
 // WriteLn('incluir data '+data.AsJSON);
 // ShowMessage('length(ListCampos) '+inttostr(length(ListCampos))+' incluir data '+data.AsJSON);
 // Fs := getDataSet.FieldDefs ;
  for i:=0 to length(ListCampos)-1 do
    begin
      lcampo := ListCampos[i];
    //   WriteLn('1 '+Fs[i].Name);
      cmp := data.FindPath(lcampo.Coluna) ;
      if (cmp <> nil) and (not ((lcampo.Coluna = getIndex) and (getTipoIndex = t_max))) then
       begin
         //WriteLn('2 '+Fs[i].Name);
         campo  := lcampo.Coluna ;
         if (campo = getIndex) then
          begin
            vIndex := data.FindPath(lcampo.Coluna).AsString ;
            //WriteLn('INDEX ' + campo + ' '+ vIndex);
          end;
         vcampo := aspas + data.FindPath(lcampo.Coluna).AsString + aspas ;
         if UpperCase(campo) = 'UUID' then
           uuid := data.FindPath(lcampo.Coluna).AsString ;
         if (Length(insert) = 0) then
          begin
            insert := campo ;
            valores:= vcampo ;
          end else begin
           insert  := insert + ',' + campo ;
           valores := valores + ',' + vcampo ;
          end;
      //    WriteLn(insert);
      //    WriteLn(valores);
       end;
    end;
  with DM do
   begin
    try
      ZQ := getQuery ;
      if getTipoIndex = t_max then
        begin
          proxid  := getProximoID ;
          insert  := insert + ','+ getIndex  ;
          valores := valores + ','+  aspas + proxid + aspas ;
        end ;
      insert := 'INSERT INTO '+getTabela+' (' + insert +') VALUES ('+valores+')';
      //WriteLn(insert);
      // ShowMessage(insert);
      //reConnect;
      ZQ.Close;
      ZQ.SQL.Text:= insert ;
      ZQ.Connection.StartTransaction;
      ZQ.ExecSQL;
      ZQ.Connection.Commit;

      if (getTipoIndex = t_uuid) or (getTipoIndex = t_sequence) then
         Result := getUUID(uuid)
       else if (getTipoIndex = t_max) then
         Result := get(proxid)
       else if (getTipoIndex = t_normal) then
         Result := get(vIndex) ;

    Except
      on E:Exception do
       begin
        ZQ.Connection.Rollback;
        raise ;//Exception.Create(E.Message);
       end;
    end;

   end;
end;

function TDao.getUUID(uuid: string): TJSONData;
var ZQ : TZQuery ;
begin
  with DM do
   begin
   // reConnect;
    ZQ := getQuery ;
//    ZQ.Active:=true;
    if ZQ.Active then
      ZQ.Close;
    ZQ.SQL.Text:= 'SELECT * FROM '+getTabela+
                  ' WHERE UUID = '+ ''''+uuid+'''' ;
    ZQ.Open;
    if ZQ.FieldByName(getIndex).IsNull then
      raise Exception.Create('Tabela '+getTabela+' UUID '+uuid+' Não Encontrado!')
     else Result := DataSetJSonST.DataSetToJSON(ZQ);
    ZQ.Close;
   end;
end;

function TDao.alterar(id: string; data: TJSONData): TJSONObject;
var
    ZQ : TZQuery ;
    i : integer ;
    alterar, campo, vcampo : string ;
    lcampo : TCamposDao ;
    cmp : TJSONData;
    aspas : string ;
begin
  alterar := '' ;
  aspas   := '''' ;
 // Fs := getDataSet.FieldDefs ;
//  Showmessage(data.AsJSON) ;
  for i:=0 to Length(ListCampos)-1 do
    begin
      lcampo := ListCampos[i];
      cmp := data.FindPath(lcampo.Coluna) ;
//       Showmessage(lcampo.Coluna) ;
      if (cmp <> nil) and (lcampo.Coluna <> getIndex) then
       begin
         campo  := lcampo.Coluna ;
//         Showmessage(lcampo.Coluna+' '+data.FindPath(campo).AsJSON) ;

         vcampo := aspas + data.FindPath(campo).AsString + aspas ;
         if (Length(alterar) = 0) then
          begin
            alterar := campo +' = '+ vcampo ;
          end else begin
            alterar := alterar + ',' + campo +' = '+ vcampo ;
          end;
       end;
    end;
  with DM do
   begin
    try
      ZQ := getQuery ;
      if ZQ.Active then
         ZQ.Close;
      alterar := 'UPDATE '+getTabela+' SET ' + alterar + ' WHERE ' + getIndex + ' = ' + '''' + id + '''';
//      Showmessage(alterar) ;
//      WriteLn(alterar);
      ZQ.SQL.Text:= alterar ;
      ZQ.Connection.StartTransaction;
      ZQ.ExecSQL;
      ZQ.Connection.Commit;
      Result := get(id) ;
    Except
      on E:Exception do
       begin
        ZQ.Connection.Rollback;
        raise ;//Exception.Create(E.Message);
       end;
    end;
   end;
end;

procedure TDao.deletar(id: string);
var  ZQ : TZQuery ;
begin
    with DM do
     begin
      try
       ZQ := getQuery ;
       if ZQ.Active then
         ZQ.Close;
       ZQ.SQL.Text:= 'DELETE FROM '+getTabela+
                     ' WHERE '+getIndex+  ' = ' + '''' + id + '''';
       ZQ.Connection.StartTransaction ;
       ZQ.ExecSQL;
       ZQ.Connection.Commit ;
      except
        on E :Exception do
         begin
          ZQ.Connection.Rollback ;
          raise ;
         end;
      end;
     end;
end;

procedure TDao.deletar(filter: TJSONData);
var ZQ : TZQuery ;
    where, operador, variavel : string ;
    i : integer ;
begin
//    sHOWMESSAGE('deletar' + SELF.ClassName );

  if (filter.Count > 0) then
   begin
     where := ' WHERE ' ;
     for i:=0 to filter.Count-1 do
      begin
       variavel := StringReplace(filter.Items[i].Items[2].AsString, '"', '''', [rfReplaceAll]);
        if UpperCase(filter.Items[i].Items[1].AsString) = 'IN' then
         begin
          variavel := StringReplace(filter.Items[i].Items[2].AsString, '''', '', [rfReplaceAll]);
         end else begin
           if variavel[1] <> '''' then  variavel := '''' + variavel ;
           if variavel[Length(variavel)] <> '''' then  variavel := variavel+'''' ;
         end;

        operador := StringReplace(filter.Items[i].Items[1].AsString, '"', '''', [rfReplaceAll]);

        if i = 0 then
          begin
             where := where + '(' + filter.Items[i].Items[0].AsString+' '+operador+' '+variavel+') '
          end else begin
            where := where + ' AND ('+filter.Items[i].Items[0].AsString+' '+operador+' '+variavel+') ' ;
          end;
      end;
   end;

  with DM do
   begin
    // reConnect;
     ZQ := getQuery ;
     if ZQ.Active then
       ZQ.Close;
     ZQ.SQL.Text:= 'DELETE FROM '+getTabela+
                   ' '+where;
     try
       ZQ.Connection.StartTransaction ;
       ZQ.ExecSQL;
       ZQ.Connection.Commit ;
       except
         on E :Exception do
          begin
           ZQ.Connection.Rollback ;
           raise ;
          end;
       end;
     end;

end;

function TDao.get(id: string): TJSONObject;
var ZQ : TZQuery ;
begin
  with DM do
   begin
    //reConnect;
    ZQ := getQuery ;
    if ZQ.Active then
       ZQ.Close;
    ZQ.SQL.Text:= 'SELECT * FROM '+getTabela+
                  ' WHERE '+ getIndex + ' = ' + ''''+ id +'''';
    ZQ.Open;
    if ZQ.FieldByName(getIndex).IsNull then
      raise Exception.Create(getTabela+' Não Encontrado! '+getIndex+' = '+ id)
     else Result := DataSetJSonST.DataSetToJSON(ZQ);
    ZQ.Close;
   end;
end;


function TDao.getDataSet: TDataSet;
begin
  result := getQuery ;
  {
  with DM do
   begin
    ZQ := getQuery ;
    ZQ.Close;
    ZQ.SQL.Text:= 'SELECT * FROM '+getTabela+
                  ' WHERE '+getIndex+  ' = ' + '''' + '-1' + '''' ;
    ZQ.Open;
    Result := ZQ ;
   end;
   }
end;

constructor TDao.Create;
begin
  inherited;
  FNumeroRegistro := 0 ;
//  sHOWMESSAGE( SELF.ClassName );
//  Query := DM.QueryNew ;
  DataSetJSonST := TDataSetJSonST.Create ;
end;

destructor TDao.destroy;
begin
 // DM.DeletaQuery(Query) ;
  DataSetJSonST.Free;
  inherited destroy;
end;

procedure TDao.addCampos(Coluna: string; Tipo: TFieldType; Tamanho: integer;
  Primario: boolean; SeNulo: boolean);
var i : integer ;
begin
  i := length(ListCampos)+1 ;
  SetLength(ListCampos, i);
  ListCampos[i-1].Coluna   := Coluna;
  ListCampos[i-1].Tipo     := Tipo;
  ListCampos[i-1].Tamanho  := Tamanho;
  ListCampos[i-1].Primario := Primario;
  ListCampos[i-1].SeNulo   := SeNulo;
end;

function TDao.getQuery: TZQuery;
begin
  result := DM.getTZQuery(getQueryName);
end;

function TDao.getProximoID: string;
var  ZQ : TZQuery ;
begin
  with DM do
   begin
    ZQ := getQuery ;
    if ZQ.Active then
       ZQ.Close;
    ZQ.SQL.Text:= 'SELECT max('+getIndex+') as id FROM '+getTabela ;
    ZQ.Open;
    if ZQ.FieldByName('id').IsNull then Result := '1'
      else  Result := intToStr(ZQ.FieldByName('id').AsInteger + 1) ;
   end;
end;

end.


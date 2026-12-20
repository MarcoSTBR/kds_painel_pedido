unit unitDataSetJSonST;

{$mode delphi}

interface

uses
  Classes, SysUtils, fpjson, DB;
  type

    { TDataSetJSonST }

    TDataSetJSonST = class
     function DataSetToJSONArray(dataSet : TDataSet) : TJSONArray ;
     function DataSetToJSON(dataSet : TDataSet) : TJSONObject ;
    end;


implementation

{ TDataSetJSonST }

function TDataSetJSonST.DataSetToJSONArray(dataSet: TDataSet): TJSONArray;
Var Jarr : TJSONArray ;
begin
  Jarr := TJSONArray.Create() ;
  dataSet.First;
  while not dataSet.EOF do
    begin
     Jarr.Add(DataSetToJSON(dataSet));
     dataSet.Next;
    end;
  result := Jarr ;
end;

function TDataSetJSonST.DataSetToJSON(dataSet: TDataSet): TJSONObject;
Var Js : TJSONObject ;
    i : integer ;
    Campo : string ;
begin
     Js := TJSONObject.Create ;
     for i:=0 to dataSet.FieldCount -1 do
        begin
          Campo := dataSet.FieldDefs[i].Name;
          if not dataSet.FieldByName(Campo).IsNull then
           begin
            if dataSet.FieldByName(Campo).DataType in [ftString, ftMemo] then
             begin
              if dataSet.FieldByName(Campo).IsNull OR (Trim(dataSet.FieldByName(Campo).AsString) = '') then
                 Js.Add(Campo, ' ')
               else Js.Add(Campo, DataSet.FieldByName(Campo).AsString)
             end else if DataSet.FieldByName(Campo).DataType in [ftDate, ftDateTime] then
                begin
                 if dataSet.FieldByName(Campo).IsNull then
                  Js.Add(Campo, FormatDateTime('YYYY-MM-DD HH:NN:SS',now))
                 else
                  Js.Add(Campo, FormatDateTime('YYYY-MM-DD HH:NN:SS',dataSet.FieldByName(Campo).AsDateTime))
                end else begin
                  if dataSet.FieldByName(Campo).IsNull then
                     Js.Add(Campo, 0)
                   else
                  if dataSet.FieldByName(Campo).DataType in [ftFloat, ftInteger] then
                    begin
                     if dataSet.FieldByName(Campo).IsNull then
                        Js.Add(Campo, '0')
                      else begin
                       if dataSet.FieldByName(Campo).DataType = ftFloat then
                          Js.Add(Campo, StringReplace(FormatFloat('000000.0########',dataSet.FieldByName(Campo).AsFloat),',','.',[rfReplaceAll])) ;
                       if dataSet.FieldByName(Campo).DataType = ftInteger then
                          Js.Add(Campo, StringReplace(FormatFloat('#######0',dataSet.FieldByName(Campo).AsFloat),',','.',[rfReplaceAll])) ;
                      end;

                    end else begin
                      if dataSet.FieldByName(Campo).IsNull then
                          Js.Add(Campo, '')
                       else Js.Add(Campo, dataSet.FieldByName(Campo).Value);
                    end;
                end
           end;
        end;
     result := Js ;
end;


end.


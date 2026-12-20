unit unitPaineldaGradeCorpo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls, StdCtrls, Graphics;
  Type

     { TPaineldaGradeCorpo }

     TPaineldaGradeCorpo = class(TPanel)
       StaticText: TStaticText;
       constructor Create(TheOwner: TComponent); override;
       destructor Destroy; override;
     private
       function getFont: TFont;
       procedure setFont(AValue: TFont);
     published
       property Font : TFont read getFont write setFont ;
     end;

implementation
Uses Controls;

{ TPaineldaGradeCorpo }

constructor TPaineldaGradeCorpo.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  Align := alClient;
  Color := clGray ;
  StaticText        := TStaticText.Create(TheOwner);
  StaticText.Parent := self;
  StaticText.Align  := alClient;
end;

destructor TPaineldaGradeCorpo.Destroy;
begin
  StaticText.Free ;
  inherited Destroy;
end;

function TPaineldaGradeCorpo.getFont: TFont;
begin
  Result := StaticText.Font;
end;

procedure TPaineldaGradeCorpo.setFont(AValue: TFont);
begin
  StaticText.Assign(AValue) ;
end;

end.


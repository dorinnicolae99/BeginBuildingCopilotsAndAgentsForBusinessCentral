namespace BusinessCentralTeaching.Copilot;

page 50111 "Item Copilot Setup"
{
    PageType = Card;
    SourceTable = "Item Copilot Setup";
    Caption = 'Item Copilot Setup';
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Endpoint; Rec."Endpoint")
                {
                    ApplicationArea = All;
                }
                field(DeploymentName; Rec."Deployment Name")
                {
                    ApplicationArea = All;
                }
                field(ApiKey; ApiKeyInput)
                {
                    Caption = 'API Key';
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;

                    trigger OnValidate()
                    begin
                        if ApiKeyInput <> '' then
                            Rec.SetApiKey(ApiKeyInput);

                        Clear(ApiKeyInput);
                        ApiKeyConfigured := Rec.HasApiKey();
                    end;
                }
                field(ApiKeyConfigured; ApiKeyConfigured)
                {
                    Caption = 'API Key Configured';
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get('') then begin
            Rec.Init();
            Rec.Insert();
        end;

        ApiKeyConfigured := Rec.HasApiKey();
    end;

    var
        ApiKeyInput: Text[250];
        ApiKeyConfigured: Boolean;
}
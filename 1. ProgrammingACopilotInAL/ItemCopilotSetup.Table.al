namespace BusinessCentralTeaching.Copilot;

table 50110 "Item Copilot Setup"
{
    Caption = 'Item Copilot Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Endpoint"; Text[250])
        {
            Caption = 'Azure OpenAI Endpoint';
        }
        field(3; "Deployment Name"; Text[100])
        {
            Caption = 'Deployment Name';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    procedure SetApiKey(ApiKey: SecretText)
    begin
        IsolatedStorage.Set(
            'ItemCopilotApiKey', ApiKey, DataScope::Company);
    end;

    procedure GetApiKey(): SecretText
    var
        ApiKey: SecretText;
    begin
        if not IsolatedStorage.Get(
            'ItemCopilotApiKey', DataScope::Company, ApiKey)
        then
            Error('Please configure the API Key in Item Copilot Setup.');

        exit(ApiKey);
    end;

    procedure HasApiKey(): Boolean
    begin
        exit(IsolatedStorage.Contains(
            'ItemCopilotApiKey', DataScope::Company));
    end;
}
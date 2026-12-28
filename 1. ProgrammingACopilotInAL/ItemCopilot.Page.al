namespace BusinessCentralTeaching.Copilot;

using System.AI;
using Microsoft.Inventory.Item;

page 50110 "Item Copilot"
{
    PageType = PromptDialog;
    Caption = 'Item Description Copilot';
    ApplicationArea = All;
    Extensible = false;

    layout
    {
        area(Prompt)
        {
            field(ItemDescription; ItemDescription)
            {
                Caption = 'Item Description';
                ApplicationArea = All;
            }
        }
        area(Content)
        {
            field(GeneratedDescription; GeneratedDescription)
            {
                Caption = 'Generated Description';
                ApplicationArea = All;
                MultiLine = true;
            }
        }
    }

    actions
    {
        area(SystemActions)
        {
            systemaction(Generate)
            {
                Caption = 'Generate';

                trigger OnAction()
                begin
                    GenerateDescription();
                end;
            }
            systemaction(OK)
            {
                Caption = 'Keep it';
            }
            systemaction(Cancel)
            {
                Caption = 'Discard';
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if CloseAction = Action::OK then
            if GeneratedDescription <> '' then begin
                ItemRec.Get(ItemRec."No.");
                ItemRec.Validate(Description,
                    CopyStr(GeneratedDescription, 1,
                        MaxStrLen(ItemRec.Description)));
                ItemRec.Modify(true);
            end;

        exit(true);
    end;

    var
        ItemRec: Record Item;
        ItemDescription: Text;
        GeneratedDescription: Text;

    procedure SetItem(Item: Record Item)
    begin
        ItemRec := Item;
        ItemDescription := Item.Description;
    end;

    local procedure GenerateDescription()
    var
        ItemCopilotSetup: Record "Item Copilot Setup";
        AzureOpenAI: Codeunit "Azure OpenAI";
        ChatMessages: Codeunit "AOAI Chat Messages";
        ChatParams: Codeunit "AOAI Chat Completion Params";
        OperationResponse: Codeunit "AOAI Operation Response";
    begin
        ItemCopilotSetup.Get('');
        ItemCopilotSetup.TestField("Endpoint");
        ItemCopilotSetup.TestField("Deployment Name");

        AzureOpenAI.SetAuthorization(
            Enum::"AOAI Model Type"::"Chat Completions",
            ItemCopilotSetup."Endpoint",
            ItemCopilotSetup."Deployment Name",
            ItemCopilotSetup.GetApiKey());

        AzureOpenAI.SetCopilotCapability(
            Enum::"Copilot Capability"::"Item Description Copilot");

        ChatParams.SetMaxTokens(100);
        ChatParams.SetTemperature(0.3);

        ChatMessages.SetPrimarySystemMessage(
            SecretStrSubstNo(
                'Generate a professional product description. ' +
                'Use a maximum of 100 characters. ' +
                'Do not invent product specifications. ' +
                'Return only the description.'));

        ChatMessages.AddUserMessage(ItemDescription);

        AzureOpenAI.GenerateChatCompletion(
            ChatMessages, ChatParams, OperationResponse);

        if OperationResponse.IsSuccess() then
            GeneratedDescription := ChatMessages.GetLastMessage()
        else
            Error('Azure OpenAI could not generate a description.');
    end;
}
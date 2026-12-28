namespace BusinessCentralTeaching.Copilot;

using Microsoft.Inventory.Item;

pageextension 50110 "Item Card Copilot" extends "Item Card"
{
    actions
    {
        addlast(Processing)
        {
            action(GenerateDescription)
            {
                ApplicationArea = All;
                Caption = 'Generate Description with Copilot';
                Image = Sparkle;

                trigger OnAction()
                var
                    ItemCopilot: Page "Item Copilot";
                begin
                    ItemCopilot.SetItem(Rec);
                    ItemCopilot.RunModal();
                end;
            }
        }
    }
}
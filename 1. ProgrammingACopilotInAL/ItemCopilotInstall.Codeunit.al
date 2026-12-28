namespace BusinessCentralTeaching.Copilot;

using System.AI;

codeunit 50110 "Item Copilot Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        CopilotCapability: Codeunit "Copilot Capability";
    begin
        if not CopilotCapability.IsCapabilityRegistered(
            Enum::"Copilot Capability"::"Item Description Copilot")
        then
            CopilotCapability.RegisterCapability(
                Enum::"Copilot Capability"::"Item Description Copilot",
                '');
    end;
}
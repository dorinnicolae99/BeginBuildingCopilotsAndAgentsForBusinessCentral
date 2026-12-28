namespace CustomerCreditReview;

using System.AI;

// Registers the agent capability when the extension is installed.
codeunit 50133 "CCRA Assistant Install"
{
    Subtype = Install;
    Access = Internal;

    trigger OnInstallAppPerDatabase()
    var
        CopilotCapability: Codeunit "Copilot Capability";
    begin
        // Avoid registering the same capability more than once.
        if not CopilotCapability.IsCapabilityRegistered(
            Enum::"Copilot Capability"::"CCRA Assistant")
        then
            // Register a preview capability using Microsoft-managed AI resources.
            CopilotCapability.RegisterCapability(
                Enum::"Copilot Capability"::"CCRA Assistant",
                Enum::"Copilot Availability"::Preview,
                Enum::"Copilot Billing Type"::"Microsoft Billed",
                '');
    end;
}